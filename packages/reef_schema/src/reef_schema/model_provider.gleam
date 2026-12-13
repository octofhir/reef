//// A `ModelProvider` for reef_fhirpath backed by FHIR StructureDefinitions.
////
//// Given a set of parsed SD resources (one per type), it indexes each type's
//// direct element types, choice expansions, and base type, then answers the
//// reef_fhirpath model interface so navigation can carry declared FHIR types
//// (`Patient.gender` -> code, `Patient.name` -> HumanName, ...).
////
//// This is the schema-backed seam that pairs with reef_fhirpath's `empty()`
//// provider. Callers load the SD JSON (e.g. from an installed package) and
//// pass the parsed resources to `build`.

import gleam/dict.{type Dict}
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import reef_fhirpath/model.{type ModelProvider, type TypeInfo}
import reef_fhirpath/value.{type FhirValue}

/// One indexed type: its base type name, whether it is a primitive, its direct
/// element types, and its choice-element expansions.
type TypeDef {
  TypeDef(
    base: String,
    is_primitive: Bool,
    elements: Dict(String, String),
    choices: Dict(String, List(#(String, TypeInfo))),
  )
}

/// Build a provider from parsed StructureDefinition resources.
pub fn build(sds: List(FhirValue)) -> ModelProvider {
  let index =
    list.fold(sds, dict.new(), fn(acc, sd) {
      case type_def(sd) {
        Ok(#(name, def)) -> dict.insert(acc, name, def)
        Error(_) -> acc
      }
    })

  model.ModelProvider(
    get_type: fn(name) {
      case dict.get(index, name) {
        Ok(def) -> Some(model.fhir(name, def.is_primitive))
        Error(_) -> Some(model.fhir(name, is_primitive_name(name)))
      }
    },
    element_type: fn(parent, element) {
      case dict.get(index, parent) {
        Ok(def) ->
          case dict.get(def.elements, element) {
            Ok(code) -> Some(model.fhir(code, is_primitive_code(index, code)))
            Error(_) -> None
          }
        Error(_) -> None
      }
    },
    choice_types: fn(parent, base) {
      case dict.get(index, parent) {
        Ok(def) ->
          case dict.get(def.choices, base) {
            Ok(cs) -> cs
            Error(_) -> []
          }
        Error(_) -> []
      }
    },
    is_derived_from: fn(derived, base) {
      derived == base || walks_to(index, derived, base, 32)
    },
  )
}

/// Walk `derived`'s base chain looking for `base`, bounded by `fuel`.
fn walks_to(
  index: Dict(String, TypeDef),
  derived: String,
  base: String,
  fuel: Int,
) -> Bool {
  case fuel <= 0 {
    True -> False
    False ->
      case dict.get(index, derived) {
        Ok(def) ->
          case def.base {
            "" -> False
            b if b == base -> True
            b -> walks_to(index, b, base, fuel - 1)
          }
        Error(_) -> False
      }
  }
}

// --- indexing one StructureDefinition ---

fn type_def(sd: FhirValue) -> Result(#(String, TypeDef), Nil) {
  case value.untag(sd) {
    value.Object(props) -> {
      use name <- try_string(props, "type")
      let base = last_segment(get_string(props, "baseDefinition"))
      let is_primitive = get_string(props, "kind") == "primitive-type"
      let elements = snapshot_elements(props)
      let #(direct, choices) = fold_elements(name, elements)
      Ok(#(name, TypeDef(base, is_primitive, direct, choices)))
    }
    _ -> Error(Nil)
  }
}

/// Partition a type's depth-1 snapshot elements into direct `name -> typeCode`
/// entries and `base -> [(field, TypeInfo)]` choice expansions.
fn fold_elements(
  type_name: String,
  elements: List(FhirValue),
) -> #(Dict(String, String), Dict(String, List(#(String, TypeInfo)))) {
  list.fold(elements, #(dict.new(), dict.new()), fn(acc, el) {
    let #(direct, choices) = acc
    case element_child(type_name, el) {
      // A plain child: Type.child with a single or first type.
      Ok(#(child, codes, False)) ->
        case codes {
          [code, ..] -> #(dict.insert(direct, child, code), choices)
          [] -> acc
        }
      // A choice child: Type.child[x] expands to child<Type> per type code.
      Ok(#(child, codes, True)) -> {
        let expansions =
          list.map(codes, fn(code) {
            #(
              child <> capitalize(code),
              model.fhir(code, is_primitive_name(code)),
            )
          })
        #(direct, dict.insert(choices, child, expansions))
      }
      Error(_) -> acc
    }
  })
}

/// Extract a depth-1 child of `type_name` from one snapshot element: its field
/// name, its type codes, and whether it is a choice (`[x]`). Deeper paths and
/// the root element itself are skipped.
fn element_child(
  type_name: String,
  el: FhirValue,
) -> Result(#(String, List(String), Bool), Nil) {
  case value.untag(el) {
    value.Object(props) -> {
      use path <- try_string(props, "path")
      case string.split(path, ".") {
        [root, field] if root == type_name -> {
          let codes = element_type_codes(props)
          case string.ends_with(field, "[x]") {
            True -> Ok(#(string.drop_end(field, 3), codes, True))
            False -> Ok(#(field, codes, False))
          }
        }
        _ -> Error(Nil)
      }
    }
    _ -> Error(Nil)
  }
}

fn element_type_codes(props: Dict(String, FhirValue)) -> List(String) {
  case dict.get(props, "type") {
    Ok(v) ->
      case value.untag(v) {
        value.Array(items) ->
          list.filter_map(items, fn(t) {
            case value.untag(t) {
              value.Object(tp) -> try_string_result(tp, "code")
              _ -> Error(Nil)
            }
          })
        _ -> []
      }
    Error(_) -> []
  }
}

fn snapshot_elements(props: Dict(String, FhirValue)) -> List(FhirValue) {
  case dict.get(props, "snapshot") {
    Ok(v) ->
      case value.untag(v) {
        value.Object(snap) ->
          case dict.get(snap, "element") {
            Ok(e) ->
              case value.untag(e) {
                value.Array(items) -> items
                _ -> []
              }
            Error(_) -> []
          }
        _ -> []
      }
    Error(_) -> []
  }
}

// --- small helpers ---

/// FHIR convention: primitive type names begin with a lowercase letter,
/// complex types and resources with an uppercase letter.
fn is_primitive_name(name: String) -> Bool {
  case string.first(name) {
    Ok(c) -> c == string.lowercase(c) && c != string.uppercase(c)
    Error(_) -> False
  }
}

fn is_primitive_code(index: Dict(String, TypeDef), code: String) -> Bool {
  case dict.get(index, code) {
    Ok(def) -> def.is_primitive
    Error(_) -> is_primitive_name(code)
  }
}

fn capitalize(s: String) -> String {
  case string.pop_grapheme(s) {
    Ok(#(first, rest)) -> string.uppercase(first) <> rest
    Error(_) -> s
  }
}

fn last_segment(url: String) -> String {
  case list.last(string.split(url, "/")) {
    Ok(seg) -> seg
    Error(_) -> url
  }
}

fn get_string(props: Dict(String, FhirValue), key: String) -> String {
  case try_string_result(props, key) {
    Ok(s) -> s
    Error(_) -> ""
  }
}

fn try_string(
  props: Dict(String, FhirValue),
  key: String,
  then: fn(String) -> Result(a, Nil),
) -> Result(a, Nil) {
  case try_string_result(props, key) {
    Ok(s) -> then(s)
    Error(_) -> Error(Nil)
  }
}

fn try_string_result(
  props: Dict(String, FhirValue),
  key: String,
) -> Result(String, Nil) {
  case dict.get(props, key) {
    Ok(v) ->
      case value.untag(v) {
        value.String(s) -> Ok(s)
        _ -> Error(Nil)
      }
    Error(_) -> Error(Nil)
  }
}
