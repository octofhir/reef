//// Validate a FHIR resource (parsed to `FhirValue`) against a nested
//// `Schema`. Walks the resource tree against the schema tree:
////   * resource type (for `kind = resource`),
////   * required elements (`min > 0`) at every depth, incl. choice groups,
////   * cardinality (0..1 vs array) at every depth,
////   * primitive type matching,
////   * choice `value[x]` typed fields,
////   * pattern[x]/fixed[x] values,
////   * unknown elements (as warnings).
////
//// BackboneElement children are validated inline (they live in the same SD).
//// Named complex types (HumanName, …) are validated by recursing into their
//// own schema, fetched through a `Resolver`; without one they are only
//// required to be JSON objects.

import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import reef_fhirpath
import reef_fhirpath/value.{type FhirValue}
import reef_schema/primitive
import reef_schema/schema.{
  type Constraint, type Element, type Schema, type Slice, type Slicing, Bounded,
}

pub type Severity {
  Violation
  Warning
}

/// Error codes mirror octofhir/fhirschema's `FhirSchemaErrorCode` (FS1xxx).
pub const code_unknown_element = "FS1001"

pub const code_expected_array = "FS1003"

pub const code_unexpected_array = "FS1004"

pub const code_wrong_type = "FS1006"

pub const code_slicing_unmatched = "FS1007"

pub const code_slicing_ambiguous = "FS1008"

pub const code_slice_cardinality = "FS1009"

pub const code_constraint = "FS1010"

pub const code_cardinality = "FS1011"

pub const code_invalid_value = "FS1014"

pub type Issue {
  Issue(severity: Severity, code: String, path: String, message: String)
}

/// Fetches the schema for a named complex type (e.g. "HumanName"), so the
/// validator can recurse into it. Return `Error(Nil)` when unavailable.
pub type Resolver =
  fn(String) -> Result(Schema, Nil)

/// A resolver that never resolves — complex types are checked only as objects.
pub fn no_resolver() -> Resolver {
  fn(_) { Error(Nil) }
}

/// Validate a resource against a schema (no complex-type resolution).
pub fn validate(sch: Schema, resource: FhirValue) -> List(Issue) {
  validate_with(sch, resource, no_resolver())
}

/// Validate a resource against a schema, recursing into complex types via the
/// given resolver.
pub fn validate_with(
  sch: Schema,
  resource: FhirValue,
  resolver: Resolver,
) -> List(Issue) {
  case resource {
    value.Object(props) ->
      list.flatten([
        check_resource_type(sch, props),
        check_elements(sch.type_name, sch.elements, props, resolver),
        check_constraints(sch.type_name, sch.constraints, resource),
      ])
    _ -> [
      Issue(
        Violation,
        code_wrong_type,
        sch.type_name,
        "resource must be a JSON object",
      ),
    ]
  }
}

fn check_resource_type(
  sch: Schema,
  props: Dict(String, FhirValue),
) -> List(Issue) {
  case sch.kind {
    "resource" ->
      case dict.get(props, "resourceType") {
        Ok(value.String(rt)) if rt == sch.type_name -> []
        Ok(value.String(rt)) -> [
          Issue(
            Violation,
            code_wrong_type,
            "resourceType",
            "resourceType is '"
              <> rt
              <> "' but schema is for '"
              <> sch.type_name
              <> "'",
          ),
        ]
        _ -> [
          Issue(
            Violation,
            code_cardinality,
            "resourceType",
            "missing resourceType",
          ),
        ]
      }
    _ -> []
  }
}

/// Validate a set of sibling elements against the object holding their data.
fn check_elements(
  owner_path: String,
  elements: Dict(String, Element),
  props: Dict(String, FhirValue),
  resolver: Resolver,
) -> List(Issue) {
  list.flatten([
    check_required(owner_path, elements, props),
    check_present(owner_path, elements, props, resolver),
    check_underscore(owner_path, elements, props),
    check_unknown(owner_path, elements, props),
  ])
}

/// Validate primitive-extension siblings (`_field`): they must reference a
/// primitive sibling element, mirror its array-ness, and each entry must be a
/// FHIR Element object (`id`/`extension` only, non-empty per ele-1).
fn check_underscore(
  owner_path: String,
  elements: Dict(String, Element),
  props: Dict(String, FhirValue),
) -> List(Issue) {
  dict.to_list(props)
  |> list.filter(fn(pair) { string.starts_with(pair.0, "_") })
  |> list.flat_map(fn(pair) {
    let #(key, val) = pair
    let sibling = string.drop_start(key, 1)
    let path = owner_path <> "._" <> sibling
    case dict.get(elements, sibling) {
      Error(_) -> [
        Issue(
          Violation,
          code_unknown_element,
          path,
          "primitive extension '" <> key <> "' has no matching sibling element",
        ),
      ]
      Ok(el) ->
        case is_primitive_element(el) {
          False -> [
            Issue(
              Violation,
              code_wrong_type,
              path,
              "primitive extension '"
                <> key
                <> "' is only valid on primitive elements",
            ),
          ]
          True -> check_underscore_shape(path, key, el, val)
        }
    }
  })
}

fn check_underscore_shape(
  path: String,
  key: String,
  el: Element,
  val: FhirValue,
) -> List(Issue) {
  case schema.is_array(el), val {
    True, value.Array(items) ->
      list.index_map(items, fn(item, i) { #(item, i) })
      |> list.flat_map(fn(pair) {
        let #(item, i) = pair
        case item {
          value.Null -> []
          _ ->
            check_element_object(path <> "[" <> int.to_string(i) <> "]", item)
        }
      })
    True, _ -> [
      Issue(
        Violation,
        code_expected_array,
        path,
        key <> " must be an array (sibling primitive is repeating)",
      ),
    ]
    False, value.Array(_) -> [
      Issue(
        Violation,
        code_unexpected_array,
        path,
        key <> " must be an Element object, not an array (sibling is scalar)",
      ),
    ]
    False, _ -> check_element_object(path, val)
  }
}

/// A FHIR Element subpart: an object with only `id`/`extension`, non-empty.
fn check_element_object(path: String, v: FhirValue) -> List(Issue) {
  case v {
    value.Object(obj) ->
      case dict.size(obj) {
        0 -> [
          Issue(
            Violation,
            code_constraint,
            path,
            "constraint ele-1 failed: Element subpart must have content (id or extension)",
          ),
        ]
        _ ->
          dict.keys(obj)
          |> list.filter(fn(k) { k != "id" && k != "extension" })
          |> list.map(fn(k) {
            Issue(
              Violation,
              code_unknown_element,
              path,
              "unknown key '" <> k <> "' in Element (allowed: id, extension)",
            )
          })
      }
    _ -> [
      Issue(
        Violation,
        code_wrong_type,
        path,
        "Element subpart must be an object with id/extension",
      ),
    ]
  }
}

fn is_primitive_element(el: Element) -> Bool {
  case el.types {
    [] -> False
    types -> list.all(types, is_primitive)
  }
}

fn check_required(
  owner_path: String,
  elements: Dict(String, Element),
  props: Dict(String, FhirValue),
) -> List(Issue) {
  dict.to_list(elements)
  |> list.flat_map(fn(pair) {
    let #(name, el) = pair
    case el.choices, el.choice_of {
      // Choice parent: satisfied by any one typed field being present.
      [_, ..], _ ->
        case el.min > 0 && !list.any(el.choices, dict.has_key(props, _)) {
          True -> [
            Issue(
              Violation,
              code_cardinality,
              owner_path <> "." <> name,
              "missing required choice element (one of "
                <> string.join(el.choices, ", ")
                <> ")",
            ),
          ]
          False -> []
        }
      // Typed choice child: requiredness is enforced by the parent.
      _, Some(_) -> []
      _, None ->
        case el.min > 0 && !dict.has_key(props, name) {
          True -> [
            Issue(
              Violation,
              code_cardinality,
              owner_path <> "." <> name,
              "missing required element '" <> name <> "'",
            ),
          ]
          False -> []
        }
    }
  })
}

fn check_present(
  owner_path: String,
  elements: Dict(String, Element),
  props: Dict(String, FhirValue),
  resolver: Resolver,
) -> List(Issue) {
  dict.to_list(props)
  |> list.flat_map(fn(pair) {
    let #(key, val) = pair
    case key == "resourceType" || string.starts_with(key, "_") {
      True -> []
      False ->
        case dict.get(elements, key) {
          Ok(el) -> check_value(owner_path, key, el, val, resolver)
          Error(_) -> []
        }
    }
  })
}

fn check_value(
  owner_path: String,
  key: String,
  el: Element,
  val: FhirValue,
  resolver: Resolver,
) -> List(Issue) {
  let path = owner_path <> "." <> key
  let cardinality = case schema.is_array(el), val {
    False, value.Array(_) -> [
      Issue(
        Violation,
        code_cardinality,
        path,
        "'" <> key <> "' is 0..1 but has multiple values",
      ),
    ]
    _, _ -> []
  }
  let items = case val {
    value.Array(xs) -> xs
    single -> [single]
  }
  let slicing = case el.slicing, val {
    Some(sl), value.Array(xs) -> check_slicing(path, sl, xs)
    _, _ -> []
  }
  list.flatten([
    cardinality,
    slicing,
    list.flat_map(items, fn(item) { check_item(path, key, el, item, resolver) }),
  ])
}

/// Classify each array item into its slice, enforce the slicing rules
/// (closed/openAtEnd) and per-slice cardinality. Only slices with a derived
/// discriminator pattern participate — undecidable slices are skipped.
fn check_slicing(
  path: String,
  slicing: Slicing,
  items: List(FhirValue),
) -> List(Issue) {
  let slices =
    list.filter(slicing.slices, fn(s) {
      case s.match_pattern {
        Some(_) -> True
        None -> False
      }
    })
  case slices {
    [] -> []
    _ -> {
      let init = SliceState(counts: dict.new(), last_matched: -1, issues: [])
      let state =
        index_fold(items, init, fn(st, item, i) {
          classify_item(path, slices, slicing.rules, st, item, i)
        })
      let card = slice_cardinality(path, slices, state.counts)
      list.append(list.reverse(state.issues), card)
    }
  }
}

type SliceState {
  SliceState(counts: Dict(String, Int), last_matched: Int, issues: List(Issue))
}

fn classify_item(
  path: String,
  slices: List(Slice),
  rules: String,
  st: SliceState,
  item: FhirValue,
  i: Int,
) -> SliceState {
  let item_path = path <> "[" <> int.to_string(i) <> "]"
  let matched =
    list.filter_map(slices, fn(s) {
      case s.match_pattern {
        Some(p) ->
          case subsumes(p, item) {
            True -> Ok(s.name)
            False -> Error(Nil)
          }
        None -> Error(Nil)
      }
    })
  case matched {
    [name] ->
      SliceState(
        ..st,
        counts: dict.insert(
          st.counts,
          name,
          1 + result_unwrap(dict.get(st.counts, name), 0),
        ),
        last_matched: i,
      )
    [] ->
      case rules {
        "closed" ->
          SliceState(..st, issues: [
            Issue(
              Violation,
              code_slicing_unmatched,
              item_path,
              "item does not match any defined slice (closed slicing)",
            ),
            ..st.issues
          ])
        "openAtEnd" ->
          case st.last_matched >= 0 && i < st.last_matched {
            True ->
              SliceState(..st, issues: [
                Issue(
                  Violation,
                  code_slicing_unmatched,
                  item_path,
                  "unmatched item appears before matched items (openAtEnd)",
                ),
                ..st.issues
              ])
            False -> st
          }
        _ -> st
      }
    many ->
      SliceState(..st, issues: [
        Issue(
          Violation,
          code_slicing_ambiguous,
          item_path,
          "item matches multiple slices: " <> string.join(many, ", "),
        ),
        ..st.issues
      ])
  }
}

fn slice_cardinality(
  path: String,
  slices: List(Slice),
  counts: Dict(String, Int),
) -> List(Issue) {
  list.flat_map(slices, fn(s) {
    let count = result_unwrap(dict.get(counts, s.name), 0)
    let min_issue = case count < s.min {
      True -> [
        Issue(
          Violation,
          code_slice_cardinality,
          path,
          "slice '"
            <> s.name
            <> "' requires minimum "
            <> int.to_string(s.min)
            <> " items, found "
            <> int.to_string(count),
        ),
      ]
      False -> []
    }
    let max_issue = case s.max {
      Bounded(m) if count > m -> [
        Issue(
          Violation,
          code_slice_cardinality,
          path,
          "slice '"
            <> s.name
            <> "' allows maximum "
            <> int.to_string(m)
            <> " items, found "
            <> int.to_string(count),
        ),
      ]
      _ -> []
    }
    list.append(min_issue, max_issue)
  })
}

fn result_unwrap(r: Result(Int, Nil), default: Int) -> Int {
  case r {
    Ok(x) -> x
    Error(_) -> default
  }
}

fn index_fold(items: List(a), init: b, f: fn(b, a, Int) -> b) -> b {
  list.index_fold(items, init, fn(acc, item, i) { f(acc, item, i) })
}

fn check_item(
  path: String,
  key: String,
  el: Element,
  item: FhirValue,
  resolver: Resolver,
) -> List(Issue) {
  let pattern_issues = case el.pattern {
    Some(p) ->
      case subsumes(p.value, item) {
        True -> []
        False -> [
          Issue(
            Violation,
            code_invalid_value,
            path,
            "'" <> key <> "' does not match the fixed/pattern value",
          ),
        ]
      }
    None -> []
  }
  let structural = case dict.size(el.elements) > 0 {
    // BackboneElement — validate its children inline.
    True ->
      case item {
        value.Object(sub) -> check_elements(path, el.elements, sub, resolver)
        _ -> [
          Issue(
            Violation,
            code_wrong_type,
            path,
            "'" <> key <> "' must be an object",
          ),
        ]
      }
    False ->
      case el.types {
        [] -> []
        types -> check_type(path, key, item, types, resolver)
      }
  }
  list.flatten([
    pattern_issues,
    check_constraints(path, el.constraints, item),
    structural,
  ])
}

/// Evaluate an element's FHIRPath invariants against its node. Conservative:
/// an invariant is only flagged when it evaluates to an explicit `false`;
/// evaluation errors (unsupported functions, terminology) and empty/non-boolean
/// results are skipped rather than reported.
fn check_constraints(
  path: String,
  constraints: List(Constraint),
  node: FhirValue,
) -> List(Issue) {
  list.flat_map(constraints, fn(c) {
    case reef_fhirpath.evaluate(c.expression, node) {
      Ok([value.Boolean(False)]) -> [
        Issue(
          constraint_severity(c.severity),
          code_constraint,
          path,
          "constraint " <> c.key <> " failed: " <> c.human,
        ),
      ]
      _ -> []
    }
  })
}

fn constraint_severity(severity: String) -> Severity {
  case severity {
    "error" -> Violation
    _ -> Warning
  }
}

fn check_type(
  path: String,
  key: String,
  item: FhirValue,
  types: List(String),
  resolver: Resolver,
) -> List(Issue) {
  let #(prims, complexes) = list.partition(types, is_primitive)
  // A primitive whose JSON type matches wins; then its FHIR format/range is
  // checked. Otherwise fall through to complex-type handling.
  case list.find(prims, fn(code) { prim_match(item, code) }) {
    Ok(code) -> check_format(path, item, code)
    Error(_) ->
      case complexes {
        [] -> [
          Issue(
            Violation,
            code_wrong_type,
            path,
            "'"
              <> key
              <> "' has wrong type "
              <> kind_name(item)
              <> " (expected "
              <> string.join(types, "|")
              <> ")",
          ),
        ]
        _ ->
          case is_reference_type(complexes), item {
            True, _ -> check_reference(path, item)
            False, value.Object(sub) ->
              recurse_complex(path, key, sub, complexes, resolver)
            False, _ -> [
              Issue(
                Violation,
                code_wrong_type,
                path,
                "'"
                  <> key
                  <> "' must be an object ("
                  <> string.join(complexes, "|")
                  <> ")",
              ),
            ]
          }
      }
  }
}

/// FHIR format/range validation for a primitive whose JSON type already
/// matched (regex, integer bounds, calendar validity).
fn check_format(path: String, item: FhirValue, code: String) -> List(Issue) {
  case primitive.check(item, type_leaf(code)) {
    Ok(_) -> []
    Error(msg) -> [Issue(Violation, code_invalid_value, path, msg)]
  }
}

fn is_reference_type(complexes: List(String)) -> Bool {
  list.any(complexes, fn(c) { type_leaf(c) == "Reference" })
}

/// A FHIR Reference must be an object carrying at least one of
/// `reference` (string), `identifier`, or `display` (string).
fn check_reference(path: String, item: FhirValue) -> List(Issue) {
  case item {
    value.Object(obj) -> {
      let has_reference = case dict.get(obj, "reference") {
        Ok(value.String(_)) -> True
        _ -> False
      }
      let has_identifier = dict.has_key(obj, "identifier")
      let has_display = case dict.get(obj, "display") {
        Ok(value.String(_)) -> True
        _ -> False
      }
      case has_reference || has_identifier || has_display {
        True -> []
        False -> [
          Issue(
            Violation,
            code_cardinality,
            path,
            "Reference must have at least one of: reference, identifier, display",
          ),
        ]
      }
    }
    _ -> [
      Issue(Violation, code_wrong_type, path, "Reference must be an object"),
    ]
  }
}

/// Recurse into the first complex type whose schema the resolver provides;
/// if none resolve, accept the value as an opaque object.
fn recurse_complex(
  path: String,
  _key: String,
  sub: Dict(String, FhirValue),
  complexes: List(String),
  resolver: Resolver,
) -> List(Issue) {
  case first_resolvable(complexes, resolver) {
    Ok(schema_for_type) ->
      check_elements(path, schema_for_type.elements, sub, resolver)
    Error(_) -> []
  }
}

fn first_resolvable(
  codes: List(String),
  resolver: Resolver,
) -> Result(Schema, Nil) {
  case codes {
    [] -> Error(Nil)
    [code, ..rest] ->
      case resolver(type_leaf(code)) {
        Ok(s) -> Ok(s)
        Error(_) -> first_resolvable(rest, resolver)
      }
  }
}

fn check_unknown(
  owner_path: String,
  elements: Dict(String, Element),
  props: Dict(String, FhirValue),
) -> List(Issue) {
  dict.keys(props)
  |> list.filter(fn(k) {
    k != "resourceType"
    && !string.starts_with(k, "_")
    && !dict.has_key(elements, k)
  })
  |> list.map(fn(k) {
    Issue(
      Warning,
      code_unknown_element,
      owner_path <> "." <> k,
      "unknown element '" <> k <> "'",
    )
  })
}

// --- primitive typing ---

fn is_primitive(code: String) -> Bool {
  case primitive_kind(type_leaf(code)) {
    Ok(_) -> True
    Error(_) -> False
  }
}

fn prim_match(v: FhirValue, code: String) -> Bool {
  case primitive_kind(type_leaf(code)) {
    Ok("boolean") -> is_boolean(v)
    Ok("integer") -> is_integer(v)
    Ok("decimal") -> is_number(v)
    Ok("string") -> is_stringish(v)
    _ -> False
  }
}

fn primitive_kind(code: String) -> Result(String, Nil) {
  case code {
    "boolean" -> Ok("boolean")
    "integer" | "unsignedInt" | "positiveInt" | "integer64" -> Ok("integer")
    "decimal" -> Ok("decimal")
    "string"
    | "String"
    | "code"
    | "id"
    | "uri"
    | "url"
    | "canonical"
    | "oid"
    | "uuid"
    | "markdown"
    | "base64Binary"
    | "date"
    | "dateTime"
    | "time"
    | "instant"
    | "xhtml" -> Ok("string")
    _ -> Error(Nil)
  }
}

// --- pattern subsumption ---

/// Does `pattern` subsume `actual`? Primitives must be equal; objects require
/// every pattern key to be present and subsumed; arrays require every pattern
/// item to have a match.
fn subsumes(pattern: FhirValue, actual: FhirValue) -> Bool {
  case pattern, actual {
    value.Object(pp), value.Object(ap) ->
      dict.to_list(pp)
      |> list.all(fn(pair) {
        let #(k, pv) = pair
        case dict.get(ap, k) {
          Ok(av) -> subsumes(pv, av)
          Error(_) -> False
        }
      })
    value.Array(pi), value.Array(ai) ->
      list.all(pi, fn(p) { list.any(ai, fn(a) { subsumes(p, a) }) })
    value.Array(_), _ -> False
    _, _ -> equal_scalar(pattern, actual)
  }
}

fn equal_scalar(a: FhirValue, b: FhirValue) -> Bool {
  case a, b {
    value.Boolean(x), value.Boolean(y) -> x == y
    value.Integer(x), value.Integer(y) -> x == y
    value.Decimal(x), value.Decimal(y) -> x == y
    value.String(x), value.String(y) -> x == y
    value.Date(x), value.Date(y) -> x == y
    value.DateTime(x), value.DateTime(y) -> x == y
    value.Time(x), value.Time(y) -> x == y
    _, _ -> a == b
  }
}

// --- value kind helpers ---

fn is_boolean(v: FhirValue) -> Bool {
  case v {
    value.Boolean(_) -> True
    _ -> False
  }
}

fn is_integer(v: FhirValue) -> Bool {
  case v {
    value.Integer(_) -> True
    _ -> False
  }
}

fn is_number(v: FhirValue) -> Bool {
  case v {
    value.Integer(_) | value.Decimal(_) -> True
    _ -> False
  }
}

fn is_stringish(v: FhirValue) -> Bool {
  case v {
    value.String(_) | value.Date(_) | value.DateTime(_) | value.Time(_) -> True
    _ -> False
  }
}

fn kind_name(v: FhirValue) -> String {
  case v {
    value.Boolean(_) -> "boolean"
    value.Integer(_) -> "integer"
    value.Decimal(_) -> "decimal"
    value.String(_) -> "string"
    value.Object(_) -> "object"
    value.Array(_) -> "array"
    _ -> "value"
  }
}

fn type_leaf(code: String) -> String {
  case list.last(string.split(code, "/")) {
    Ok(x) ->
      case list.last(string.split(x, ".")) {
        Ok(y) -> y
        Error(_) -> x
      }
    Error(_) -> code
  }
}
