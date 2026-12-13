/// Path navigation and property access implementation
/// 
/// This module handles traversing FHIR resources and complex data structures,
/// including property access, polymorphic type handling, and collection flattening.
import gleam/dict
import gleam/list
import gleam/option
import gleam/string
import reef_fhirpath/context.{type EvaluationContext}
import reef_fhirpath/error.{type EvaluationError}
import reef_fhirpath/value.{type Collection, type FhirValue}

/// Navigate a path from a base value
pub fn navigate_path(
  base: FhirValue,
  path: String,
) -> Result(Collection, EvaluationError) {
  case string.is_empty(path) {
    True -> Ok([base])
    False -> get_property(base, path)
  }
}

/// Navigate an identifier (property name) within the current context
pub fn navigate_identifier(
  name: String,
  context: EvaluationContext,
) -> Result(Collection, EvaluationError) {
  case name {
    // Special built-in identifiers
    "$this" ->
      case context.get_this(context) {
        option.Some(this_value) -> Ok([this_value])
        option.None -> Error(error.unknown_variable("this"))
      }
    "$index" ->
      case context.get_index(context) {
        option.Some(index_value) -> Ok([value.Integer(index_value)])
        option.None -> Error(error.unknown_variable("index"))
      }
    "$total" ->
      case dict.get(context.variables, "total") {
        Ok(total_value) -> Ok([total_value])
        Error(_) -> Error(error.unknown_variable("total"))
      }
    // Regular property access on current context
    _ -> get_property_from_current(name, context)
  }
}

/// Get a property from a FhirValue
pub fn get_property(
  object: FhirValue,
  property: String,
) -> Result(Collection, EvaluationError) {
  // Navigate through any declared-type tag to the structural value.
  case value.untag(object) {
    value.Object(properties) -> get_object_property(properties, property)
    value.Array(items) -> get_array_property(items, property)
    _ -> Ok([])
    // Non-objects return empty collection in FHIRPath
  }
}

/// Get array elements as a collection
pub fn get_array_elements(
  array: FhirValue,
) -> Result(Collection, EvaluationError) {
  case array {
    value.Array(items) -> Ok(items)
    _ -> Error(error.type_error("Expected array type", "array access"))
  }
}

/// Get property from the current context
fn get_property_from_current(
  property: String,
  context: EvaluationContext,
) -> Result(Collection, EvaluationError) {
  let current = context.get_current(context)
  case current {
    // A leading identifier that names the resource type is the identity of the
    // context node (FHIRPath: `Patient.name` on a Patient resource == `name`).
    value.Object(properties) ->
      case dict.get(properties, "resourceType") {
        Ok(value.String(rt)) if rt == property -> Ok([current])
        _ -> get_property(current, property)
      }
    _ -> get_property(current, property)
  }
}

/// Get property from an object's properties dictionary
fn get_object_property(
  properties: dict.Dict(String, FhirValue),
  property: String,
) -> Result(Collection, EvaluationError) {
  case dict.get(properties, property) {
    Ok(prop_value) -> Ok(spread(prop_value))
    Error(_) -> {
      // Try polymorphic property matching
      case find_polymorphic_property(properties, property) {
        Ok(values) -> Ok(list.flat_map(values, spread))
        Error(_) -> Ok([])
        // Property not found returns empty (FHIRPath semantics)
      }
    }
  }
}

/// Spread a value into a flat collection. FHIR stores 0..* elements as JSON
/// arrays, but a FHIRPath collection is always flat — navigating into an array
/// field yields its items, not a nested array.
fn spread(v: FhirValue) -> Collection {
  case v {
    value.Array(items) -> items
    other -> [other]
  }
}

/// Get property from each item in an array
fn get_array_property(
  items: List(FhirValue),
  property: String,
) -> Result(Collection, EvaluationError) {
  let results = list.map(items, fn(item) { get_property(item, property) })

  case
    list.try_fold(results, [], fn(acc, result) {
      case result {
        Ok(collection) -> Ok(list.append(acc, collection))
        Error(_) -> Ok(acc)
        // Skip errors in array property access
      }
    })
  {
    Ok(flattened) -> Ok(flattened)
    Error(e) -> Error(e)
  }
}

/// Find polymorphic properties (e.g., value[x] -> valueString, valueInteger)
fn find_polymorphic_property(
  properties: dict.Dict(String, FhirValue),
  property: String,
) -> Result(Collection, EvaluationError) {
  // Check if this is a polymorphic property pattern
  case string.ends_with(property, "[x]") {
    True -> {
      let base_name = string.slice(property, 0, string.length(property) - 3)
      find_polymorphic_matches(properties, base_name)
    }
    False -> {
      // Check if property might be a concrete polymorphic implementation
      find_polymorphic_base(properties, property)
    }
  }
}

/// Find all properties that match a polymorphic base name
fn find_polymorphic_matches(
  properties: dict.Dict(String, FhirValue),
  base_name: String,
) -> Result(Collection, EvaluationError) {
  let matches =
    dict.fold(properties, [], fn(acc, key, value) {
      case string.starts_with(key, base_name) && key != base_name {
        True -> [value, ..acc]
        False -> acc
      }
    })

  case matches {
    [] ->
      Error(error.runtime_error(
        "Property not found: " <> base_name <> "[x]",
        "polymorphic property access",
      ))
    _ -> Ok(list.reverse(matches))
  }
}

/// Resolve a choice element accessed by its base name, e.g. `value` matching a
/// stored `valueQuantity`/`valueString`. A FHIR choice element is always named
/// `<base><Type>` with the type suffix capitalised, so we accept keys that
/// start with `property` and whose next character is an uppercase letter.
fn find_polymorphic_base(
  properties: dict.Dict(String, FhirValue),
  property: String,
) -> Result(Collection, EvaluationError) {
  let matches =
    dict.fold(properties, [], fn(acc, key, value) {
      case
        key != property
        && string.starts_with(key, property)
        && has_type_suffix(key, property)
      {
        True -> [value, ..acc]
        False -> acc
      }
    })

  case matches {
    [] ->
      Error(error.runtime_error(
        "Property not found: " <> property,
        "polymorphic property access",
      ))
    _ -> Ok(list.reverse(matches))
  }
}

/// True when `key` is `base` followed by an uppercase-initial type suffix.
fn has_type_suffix(key: String, base: String) -> Bool {
  let first = string.slice(key, string.length(base), 1)
  first != ""
  && first == string.uppercase(first)
  && first != string.lowercase(first)
}

/// Resolve polymorphic property access
pub fn resolve_polymorphic_property(
  value: FhirValue,
  property: String,
) -> Result(Collection, EvaluationError) {
  case value {
    value.Object(properties) -> find_polymorphic_property(properties, property)
    _ ->
      Error(error.type_error(
        "Polymorphic properties only available on objects",
        "polymorphic access",
      ))
  }
}

/// Check if property matches a type suffix for polymorphic types
pub fn match_type_suffix(property: String, value_type: String) -> Bool {
  case string.split(property, value_type) {
    [_prefix, ""] -> True
    // Property ends with value_type
    _ -> False
  }
}

/// Advanced path navigation with multiple segments
pub fn navigate_path_segments(
  base: FhirValue,
  segments: List(String),
) -> Result(Collection, EvaluationError) {
  case segments {
    [] -> Ok([base])
    [first, ..rest] -> {
      case get_property(base, first) {
        Ok(intermediate_collection) -> {
          case rest {
            [] -> Ok(intermediate_collection)
            _ -> {
              // Continue navigation from each item in the collection
              let results =
                list.map(intermediate_collection, fn(item) {
                  navigate_path_segments(item, rest)
                })

              case
                list.try_fold(results, [], fn(acc, result) {
                  case result {
                    Ok(items) -> Ok(list.append(acc, items))
                    Error(e) -> Error(e)
                  }
                })
              {
                Ok(flattened) -> Ok(flattened)
                Error(e) -> Error(e)
              }
            }
          }
        }
        Error(e) -> Error(e)
      }
    }
  }
}

/// Parse and navigate a dot-separated path
pub fn navigate_dot_path(
  base: FhirValue,
  path: String,
) -> Result(Collection, EvaluationError) {
  let segments = string.split(path, ".")
  navigate_path_segments(base, segments)
}

/// Check if a value has a specific property
pub fn has_property(value: FhirValue, property: String) -> Bool {
  case value {
    value.Object(properties) -> dict.has_key(properties, property)
    _ -> False
  }
}

/// Get all property names from an object
pub fn get_property_names(value: FhirValue) -> List(String) {
  case value {
    value.Object(properties) -> dict.keys(properties)
    _ -> []
  }
}

/// Safe property access that returns a default value
pub fn get_property_or_default(
  object: FhirValue,
  property: String,
  default: FhirValue,
) -> FhirValue {
  case get_property(object, property) {
    Ok([single]) -> single
    Ok([]) -> default
    Ok(multiple) -> value.Array(multiple)
    Error(_) -> default
  }
}

/// Navigate with context switching for each step
pub fn navigate_with_context(
  base: FhirValue,
  path: String,
  context: EvaluationContext,
) -> Result(Collection, EvaluationError) {
  let _new_context = context.with_current(context, base)
  case get_property(base, path) {
    Ok(collection) -> {
      // Update context for each result
      let updated_collection =
        list.map(collection, fn(item) {
          // This would typically update context for nested evaluations
          item
        })
      Ok(updated_collection)
    }
    Error(e) -> Error(e)
  }
}

/// Filter navigation - only return items that have the property
pub fn navigate_where_has_property(
  base_collection: Collection,
  property: String,
) -> Collection {
  list.filter(base_collection, fn(item) { has_property(item, property) })
}

/// Complex property access patterns for FHIR resources
pub fn get_fhir_property(
  resource: FhirValue,
  property: String,
) -> Result(Collection, EvaluationError) {
  case property {
    // Handle FHIR-specific property patterns
    "id" -> get_resource_id(resource)
    "meta" -> get_resource_meta(resource)
    "resourceType" -> get_resource_type(resource)
    _ -> get_property(resource, property)
  }
}

/// Get resource ID from FHIR resource
fn get_resource_id(resource: FhirValue) -> Result(Collection, EvaluationError) {
  case resource {
    value.Object(properties) -> {
      case dict.get(properties, "id") {
        Ok(id_value) -> Ok([id_value])
        Error(_) -> Ok([])
      }
    }
    _ -> Error(error.type_error("Expected FHIR resource", "resource id access"))
  }
}

/// Get resource meta from FHIR resource
fn get_resource_meta(
  resource: FhirValue,
) -> Result(Collection, EvaluationError) {
  case resource {
    value.Object(properties) -> {
      case dict.get(properties, "meta") {
        Ok(meta_value) -> Ok([meta_value])
        Error(_) -> Ok([])
      }
    }
    _ ->
      Error(error.type_error("Expected FHIR resource", "resource meta access"))
  }
}

/// Get resource type from FHIR resource
fn get_resource_type(
  resource: FhirValue,
) -> Result(Collection, EvaluationError) {
  case resource {
    value.Object(properties) -> {
      case dict.get(properties, "resourceType") {
        Ok(type_value) -> Ok([type_value])
        Error(_) -> Ok([])
      }
    }
    _ ->
      Error(error.type_error("Expected FHIR resource", "resource type access"))
  }
}
