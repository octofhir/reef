//// Model layer for FHIRPath: a `TypeInfo` carried on values so declared FHIR
//// types survive navigation, and a `ModelProvider` interface that resolves
//// element types and subtype relationships from a FHIR model.
////
//// This mirrors octofhir/fhirpath-rs's `octofhir-fhir-model` crate. The
//// interface is a record of functions so it can be injected: reef_fhirpath
//// ships an `empty()` provider with no FHIR knowledge, while downstream
//// packages (reef_schema / reef_cli) build a StructureDefinition-backed one
//// and pass it into evaluation.

import gleam/option.{type Option}

/// The type identity carried on a value. The `(namespace, name)` pair is the
/// real model type; `namespace` distinguishes System primitives ("String",
/// "Integer") from FHIR primitives ("code", "uri", "date"), which `is`/`as`/
/// `type()`/`ofType` all key off. `is_primitive` marks scalar leaf types.
pub type TypeInfo {
  TypeInfo(namespace: String, name: String, is_primitive: Bool)
}

/// A System (FHIRPath) primitive type: Boolean, String, Integer, Decimal,
/// Date, DateTime, Time, Quantity.
pub fn system(name: String) -> TypeInfo {
  TypeInfo(namespace: "System", name: name, is_primitive: True)
}

/// A FHIR type (primitive like `code`/`uri` or complex like `Patient`/`Quantity`).
pub fn fhir(name: String, is_primitive: Bool) -> TypeInfo {
  TypeInfo(namespace: "FHIR", name: name, is_primitive: is_primitive)
}

/// True when both parts of the identity match.
pub fn equal(a: TypeInfo, b: TypeInfo) -> Bool {
  a.namespace == b.namespace && a.name == b.name
}

/// The injectable model interface. Four functions carry the weight:
/// `element_type` (navigation), `choice_types` (value[x]), `is_derived_from`
/// (is/as/ofType subtyping), and `get_type` (name -> TypeInfo).
pub type ModelProvider {
  ModelProvider(
    /// Resolve a named type (e.g. "Patient", "code") to its TypeInfo.
    get_type: fn(String) -> Option(TypeInfo),
    /// The declared type of `element` on a parent of the given FHIR type name,
    /// e.g. ("Patient", "gender") -> FHIR code.
    element_type: fn(String, String) -> Option(TypeInfo),
    /// Expand a choice element: ("Observation", "value") -> [("valueQuantity",
    /// Quantity), ("valueString", string), ...]. Empty when not a choice.
    choice_types: fn(String, String) -> List(#(String, TypeInfo)),
    /// Is `derived` the same as, or transitively derived from, `base`
    /// (both FHIR type names)?
    is_derived_from: fn(String, String) -> Bool,
  )
}

/// A provider with no FHIR knowledge: types resolve to nothing, subtyping is
/// name equality. Evaluation with this provider behaves exactly as it did
/// before the model layer existed (no values get tagged).
pub fn empty() -> ModelProvider {
  ModelProvider(
    get_type: fn(_name) { option.None },
    element_type: fn(_parent, _element) { option.None },
    choice_types: fn(_parent, _base) { [] },
    is_derived_from: fn(derived, base) { derived == base },
  )
}
