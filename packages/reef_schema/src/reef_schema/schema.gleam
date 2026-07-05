//// A FHIRSchema — a StructureDefinition distilled into a **nested** element
//// tree, the shape used by octofhir/fhirschema. The SD `snapshot.element`
//// list carries flat dotted paths (`Patient.contact.name.family`); we fold
//// them into a tree where BackboneElements own their children in `elements`,
//// choice elements (`value[x]`) are expanded into a parent (carrying the list
//// of `choices`) plus one typed child per allowed type (`valueString`, …),
//// and cardinality/binding/pattern/constraints are attached per node.
////
//// Complex named types (HumanName, Identifier, …) are not inlined — their
//// internals live in their own StructureDefinitions; the validator recurses
//// into them through a resolver.

import gleam/dict.{type Dict}
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import reef_fhirpath/json
import reef_fhirpath/value.{type FhirValue}

pub type Cardinality {
  Bounded(Int)
  Unbounded
}

/// Value-set binding on an element (strength + optional value set).
pub type Binding {
  Binding(strength: String, value_set: Option(String))
}

/// A pattern[x]/fixed[x] value the element's data must contain/equal.
pub type Pattern {
  Pattern(type_name: String, value: FhirValue)
}

/// A FHIRPath invariant declared on an element (or the resource root).
pub type Constraint {
  Constraint(key: String, expression: String, human: String, severity: String)
}

/// One node of the schema tree.
pub type Element {
  Element(
    types: List(String),
    min: Int,
    max: Cardinality,
    /// For a `value[x]` parent: the expanded field names (`valueString`…).
    choices: List(String),
    /// For a typed choice child: the choice group's base field name.
    choice_of: Option(String),
    binding: Option(Binding),
    pattern: Option(Pattern),
    /// Nested (BackboneElement) children, keyed by field name.
    elements: Dict(String, Element),
    constraints: List(Constraint),
  )
}

pub type Schema {
  Schema(
    url: String,
    name: String,
    type_name: String,
    kind: String,
    elements: Dict(String, Element),
    constraints: List(Constraint),
  )
}

/// An empty element node (used while building intermediate tree nodes).
pub fn empty_element() -> Element {
  Element(
    types: [],
    min: 0,
    max: Unbounded,
    choices: [],
    choice_of: None,
    binding: None,
    pattern: None,
    elements: dict.new(),
    constraints: [],
  )
}

/// Is this element a collection (max > 1)?
pub fn is_array(e: Element) -> Bool {
  case e.max {
    Unbounded -> True
    Bounded(n) -> n > 1
  }
}

/// The last path segment, e.g. `Patient.contact.name` -> `name`.
pub fn field_name(path: String) -> String {
  case list.last(string.split(path, ".")) {
    Ok(name) -> name
    Error(_) -> path
  }
}

// --- conversion: StructureDefinition JSON -> nested Schema ---

/// Parse a StructureDefinition JSON string into a nested FHIRSchema.
pub fn parse(sd_json: String) -> Result(Schema, String) {
  case json.parse(sd_json) {
    Error(e) -> Error(e)
    Ok(value.Object(props)) -> from_props(props)
    Ok(_) -> Error("StructureDefinition must be a JSON object")
  }
}

fn from_props(props: Dict(String, FhirValue)) -> Result(Schema, String) {
  case get_string(props, "type") {
    Error(_) -> Error("StructureDefinition has no `type`")
    Ok(type_name) -> {
      let url = get_string(props, "url") |> unwrap_str
      let name = get_string(props, "name") |> unwrap_str
      let kind = get_string(props, "kind") |> unwrap_str
      let raw = snapshot_elements(props)
      let #(tree, root_constraints) = build_tree(type_name, raw)
      Ok(Schema(
        url: url,
        name: name,
        type_name: type_name,
        kind: kind,
        elements: tree,
        constraints: root_constraints,
      ))
    }
  }
}

fn snapshot_elements(props: Dict(String, FhirValue)) -> List(FhirValue) {
  case get_object(props, "snapshot") {
    Ok(snap) ->
      case get_array(snap, "element") {
        Ok(items) -> items
        Error(_) -> []
      }
    Error(_) ->
      // Fall back to differential (self-contained validation is weaker then).
      case get_object(props, "differential") {
        Ok(diff) ->
          case get_array(diff, "element") {
            Ok(items) -> items
            Error(_) -> []
          }
        Error(_) -> []
      }
  }
}

/// A parsed SD element before tree placement.
type Raw {
  Raw(
    path: String,
    min: Int,
    max: Cardinality,
    types: List(String),
    binding: Option(Binding),
    pattern: Option(Pattern),
    constraints: List(Constraint),
    is_choice: Bool,
  )
}

fn build_tree(
  type_name: String,
  raw_elements: List(FhirValue),
) -> #(Dict(String, Element), List(Constraint)) {
  let raws = list.filter_map(raw_elements, parse_raw)
  // The root element (path == type_name) carries resource-level constraints.
  let root_constraints =
    list.filter(raws, fn(r) { r.path == type_name })
    |> list.flat_map(fn(r) { r.constraints })
  let body = list.filter(raws, fn(r) { r.path != type_name })
  let tree =
    list.fold(body, dict.new(), fn(acc, r) {
      list.fold(entries_for(type_name, r), acc, fn(tree, entry) {
        let #(segs, el) = entry
        insert_path(tree, segs, el)
      })
    })
  #(tree, root_constraints)
}

/// The tree entries an element produces: usually one, but a choice element
/// yields a parent (with `choices`) plus one typed child per allowed type.
fn entries_for(type_name: String, r: Raw) -> List(#(List(String), Element)) {
  let segs = path_segments(type_name, r.path)
  case r.is_choice, segs {
    True, [_, ..] -> {
      let base = strip_choice(segs)
      let field = last_or(base, "")
      let typed_names =
        list.map(r.types, fn(code) { field <> capitalize(type_leaf(code)) })
      let parent =
        Element(..element_of(r), types: [], choices: typed_names, binding: None)
      let parent_entry = #(base, parent)
      let child_entries =
        list.map(r.types, fn(code) {
          let child_field = field <> capitalize(type_leaf(code))
          let child_segs = replace_last(base, child_field)
          let child =
            Element(..element_of(r), types: [code], choice_of: Some(field))
          #(child_segs, child)
        })
      [parent_entry, ..child_entries]
    }
    _, _ -> [#(segs, element_of(r))]
  }
}

fn element_of(r: Raw) -> Element {
  Element(
    types: r.types,
    min: r.min,
    max: r.max,
    choices: [],
    choice_of: None,
    binding: r.binding,
    pattern: r.pattern,
    elements: dict.new(),
    constraints: r.constraints,
  )
}

/// Insert an element at a path (list of field segments), creating and merging
/// intermediate backbone nodes as needed.
fn insert_path(
  elements: Dict(String, Element),
  segs: List(String),
  el: Element,
) -> Dict(String, Element) {
  case segs {
    [] -> elements
    [seg] -> {
      let merged = case dict.get(elements, seg) {
        Ok(existing) -> merge(existing, el)
        Error(_) -> el
      }
      dict.insert(elements, seg, merged)
    }
    [seg, ..rest] -> {
      let child = case dict.get(elements, seg) {
        Ok(existing) -> existing
        Error(_) -> empty_element()
      }
      let child2 =
        Element(..child, elements: insert_path(child.elements, rest, el))
      dict.insert(elements, seg, child2)
    }
  }
}

/// Merge a freshly-inserted leaf over an existing node, keeping children that
/// were placed earlier under the same path.
fn merge(existing: Element, new: Element) -> Element {
  let kids = case dict.size(new.elements) {
    0 -> existing.elements
    _ -> dict.merge(existing.elements, new.elements)
  }
  Element(..new, elements: kids)
}

// --- raw element parsing ---

fn parse_raw(v: FhirValue) -> Result(Raw, Nil) {
  case v {
    value.Object(props) ->
      case get_string(props, "path") {
        Error(_) -> Error(Nil)
        Ok(path) -> {
          let min = get_int(props, "min") |> option.unwrap(0)
          let max = get_string(props, "max") |> unwrap_str |> parse_max
          let types = type_codes(props)
          let binding = parse_binding(props)
          let pattern = parse_pattern(props)
          let constraints = parse_constraints(props)
          let is_choice = string.ends_with(path, "[x]") || multi_typed(types)
          Ok(Raw(
            path: path,
            min: min,
            max: max,
            types: types,
            binding: binding,
            pattern: pattern,
            constraints: constraints,
            is_choice: is_choice,
          ))
        }
      }
    _ -> Error(Nil)
  }
}

fn type_codes(props: Dict(String, FhirValue)) -> List(String) {
  case get_array(props, "type") {
    Error(_) -> []
    Ok(items) ->
      list.filter_map(items, fn(t) {
        case t {
          value.Object(tp) -> get_string(tp, "code")
          _ -> Error(Nil)
        }
      })
  }
}

fn multi_typed(types: List(String)) -> Bool {
  case types {
    [] | [_] -> False
    _ -> list.length(list.unique(types)) > 1
  }
}

fn parse_binding(props: Dict(String, FhirValue)) -> Option(Binding) {
  case get_object(props, "binding") {
    Error(_) -> None
    Ok(b) ->
      case get_string(b, "strength") {
        Error(_) -> None
        Ok(strength) ->
          Some(Binding(strength, option.from_result(get_string(b, "valueSet"))))
      }
  }
}

fn parse_pattern(props: Dict(String, FhirValue)) -> Option(Pattern) {
  let keys = dict.keys(props)
  case list.find(keys, fn(k) { is_pattern_key(k) }) {
    Error(_) -> None
    Ok(key) ->
      case dict.get(props, key) {
        Ok(v) -> {
          let type_name =
            key
            |> string.replace("pattern", "")
            |> string.replace("fixed", "")
          Some(Pattern(type_name, v))
        }
        Error(_) -> None
      }
  }
}

fn is_pattern_key(k: String) -> Bool {
  {
    { string.starts_with(k, "pattern") || string.starts_with(k, "fixed") }
    && k != "pattern"
    && k != "fixed"
  }
}

fn parse_constraints(props: Dict(String, FhirValue)) -> List(Constraint) {
  case get_array(props, "constraint") {
    Error(_) -> []
    Ok(items) ->
      list.filter_map(items, fn(c) {
        case c {
          value.Object(cp) ->
            case get_string(cp, "key"), get_string(cp, "expression") {
              Ok(key), Ok(expr) ->
                Ok(Constraint(
                  key: key,
                  expression: expr,
                  human: get_string(cp, "human") |> unwrap_str,
                  severity: get_string(cp, "severity") |> unwrap_str,
                ))
              _, _ -> Error(Nil)
            }
          _ -> Error(Nil)
        }
      })
  }
}

// --- path helpers ---

/// Segments below the root, e.g. (`Patient`, `Patient.contact.name`) ->
/// `["contact", "name"]`.
fn path_segments(type_name: String, path: String) -> List(String) {
  case string.split(path, ".") {
    [head, ..rest] if head == type_name -> rest
    all -> all
  }
}

/// Drop the trailing `[x]` from the last segment.
fn strip_choice(segs: List(String)) -> List(String) {
  replace_last(segs, last_or(segs, "") |> string.replace("[x]", ""))
}

fn replace_last(segs: List(String), new_last: String) -> List(String) {
  case list.reverse(segs) {
    [_, ..init] -> list.reverse([new_last, ..init])
    [] -> [new_last]
  }
}

fn last_or(segs: List(String), default: String) -> String {
  case list.last(segs) {
    Ok(x) -> x
    Error(_) -> default
  }
}

/// The type "leaf" — for URL-coded system types take the final path segment.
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

fn capitalize(s: String) -> String {
  case string.pop_grapheme(s) {
    Ok(#(first, rest)) -> string.uppercase(first) <> rest
    Error(_) -> s
  }
}

fn parse_max(max: String) -> Cardinality {
  case max {
    "*" | "" -> Unbounded
    other ->
      case int_parse(other) {
        Ok(n) -> Bounded(n)
        Error(_) -> Unbounded
      }
  }
}

// --- small FhirValue accessors ---

fn get_string(
  props: Dict(String, FhirValue),
  key: String,
) -> Result(String, Nil) {
  case dict.get(props, key) {
    Ok(value.String(s)) -> Ok(s)
    _ -> Error(Nil)
  }
}

fn get_int(props: Dict(String, FhirValue), key: String) -> Option(Int) {
  case dict.get(props, key) {
    Ok(value.Integer(n)) -> Some(n)
    _ -> None
  }
}

fn get_object(
  props: Dict(String, FhirValue),
  key: String,
) -> Result(Dict(String, FhirValue), Nil) {
  case dict.get(props, key) {
    Ok(value.Object(o)) -> Ok(o)
    _ -> Error(Nil)
  }
}

fn get_array(
  props: Dict(String, FhirValue),
  key: String,
) -> Result(List(FhirValue), Nil) {
  case dict.get(props, key) {
    Ok(value.Array(items)) -> Ok(items)
    _ -> Error(Nil)
  }
}

fn unwrap_str(r: Result(String, Nil)) -> String {
  case r {
    Ok(s) -> s
    Error(_) -> ""
  }
}

@external(erlang, "erlang", "binary_to_integer")
fn erl_to_int(s: String) -> Int

fn int_parse(s: String) -> Result(Int, Nil) {
  case is_all_digits(s) {
    True -> Ok(erl_to_int(s))
    False -> Error(Nil)
  }
}

fn is_all_digits(s: String) -> Bool {
  case s {
    "" -> False
    _ -> string.to_graphemes(s) |> list.all(is_digit)
  }
}

fn is_digit(c: String) -> Bool {
  case c {
    "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" -> True
    _ -> False
  }
}
