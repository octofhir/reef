import gleam/dict
import gleeunit
import gleeunit/should
import reef_fhirpath/fhir_json
import reef_fhirpath/value

pub fn main() {
  gleeunit.main()
}

// Collection creation and manipulation tests

pub fn singleton_test() {
  let result = value.singleton(value.Boolean(True))
  result
  |> should.equal([value.Boolean(True)])
}

pub fn empty_collection_test() {
  let result = value.empty_collection()
  result
  |> should.equal([])
}

pub fn append_test() {
  let collection = [value.String("hello")]
  let result = value.append(collection, value.String("world"))
  result
  |> should.equal([value.String("hello"), value.String("world")])
}

pub fn concat_test() {
  let c1 = [value.Integer(1), value.Integer(2)]
  let c2 = [value.Integer(3), value.Integer(4)]
  let result = value.concat(c1, c2)
  result
  |> should.equal([
    value.Integer(1),
    value.Integer(2),
    value.Integer(3),
    value.Integer(4),
  ])
}

// Collection predicates tests

pub fn is_empty_test() {
  value.is_empty([])
  |> should.be_true

  value.is_empty([value.String("test")])
  |> should.be_false
}

pub fn is_singleton_test() {
  value.is_singleton([value.String("test")])
  |> should.be_true

  value.is_singleton([])
  |> should.be_false

  value.is_singleton([value.String("a"), value.String("b")])
  |> should.be_false
}

pub fn count_test() {
  value.count([])
  |> should.equal(0)

  value.count([value.Integer(1), value.Integer(2)])
  |> should.equal(2)
}

// Collection access tests

pub fn first_test() {
  value.first([value.String("first"), value.String("second")])
  |> should.be_ok
  |> should.equal(value.String("first"))

  value.first([])
  |> should.be_error
}

pub fn last_test() {
  value.last([value.String("first"), value.String("second")])
  |> should.be_ok
  |> should.equal(value.String("second"))

  value.last([])
  |> should.be_error
}

pub fn get_at_test() {
  let collection = [value.String("a"), value.String("b"), value.String("c")]

  value.get_at(collection, 0)
  |> should.be_ok
  |> should.equal(value.String("a"))

  value.get_at(collection, 2)
  |> should.be_ok
  |> should.equal(value.String("c"))

  value.get_at(collection, 5)
  |> should.be_error

  value.get_at(collection, -1)
  |> should.be_error
}

// Type system tests

pub fn get_type_test() {
  value.get_type(value.Boolean(True))
  |> should.equal("Boolean")

  value.get_type(value.String("test"))
  |> should.equal("String")

  value.get_type(value.Integer(42))
  |> should.equal("Integer")

  value.get_type(value.Decimal(3.14))
  |> should.equal("Decimal")

  value.get_type(value.Date("2023-01-01"))
  |> should.equal("Date")

  value.get_type(value.DateTime("2023-01-01T10:00:00Z"))
  |> should.equal("DateTime")

  value.get_type(value.Time("10:00:00"))
  |> should.equal("Time")

  value.get_type(value.Quantity(5.5, "kg"))
  |> should.equal("Quantity")

  value.get_type(value.Object(dict.new()))
  |> should.equal("Object")

  value.get_type(value.Array([]))
  |> should.equal("Array")

  value.get_type(value.Null)
  |> should.equal("Null")

  value.get_type(value.Empty)
  |> should.equal("Empty")
}

pub fn is_type_test() {
  value.is_type(value.Boolean(True), "Boolean")
  |> should.be_true

  value.is_type(value.Boolean(True), "String")
  |> should.be_false
}

pub fn can_convert_to_test() {
  // String to Integer
  value.can_convert_to(value.String("42"), "Integer")
  |> should.be_true

  value.can_convert_to(value.String("not-a-number"), "Integer")
  |> should.be_false

  // String to Decimal
  value.can_convert_to(value.String("3.14"), "Decimal")
  |> should.be_true

  // String to Boolean
  value.can_convert_to(value.String("true"), "Boolean")
  |> should.be_true

  value.can_convert_to(value.String("false"), "Boolean")
  |> should.be_true

  // Integer conversions
  value.can_convert_to(value.Integer(42), "String")
  |> should.be_true

  value.can_convert_to(value.Integer(42), "Decimal")
  |> should.be_true

  value.can_convert_to(value.Integer(42), "Boolean")
  |> should.be_true

  // Same type
  value.can_convert_to(value.String("test"), "String")
  |> should.be_true
}

pub fn convert_to_test() {
  // String to Integer
  value.convert_to(value.String("42"), "Integer")
  |> should.be_ok
  |> should.equal(value.Integer(42))

  // String to Decimal
  value.convert_to(value.String("3.14"), "Decimal")
  |> should.be_ok
  |> should.equal(value.Decimal(3.14))

  // String to Boolean
  value.convert_to(value.String("true"), "Boolean")
  |> should.be_ok
  |> should.equal(value.Boolean(True))

  value.convert_to(value.String("false"), "Boolean")
  |> should.be_ok
  |> should.equal(value.Boolean(False))

  // Integer to String
  value.convert_to(value.Integer(42), "String")
  |> should.be_ok
  |> should.equal(value.String("42"))

  // Integer to Boolean
  value.convert_to(value.Integer(0), "Boolean")
  |> should.be_ok
  |> should.equal(value.Boolean(False))

  value.convert_to(value.Integer(1), "Boolean")
  |> should.be_ok
  |> should.equal(value.Boolean(True))

  // Boolean to String
  value.convert_to(value.Boolean(True), "String")
  |> should.be_ok
  |> should.equal(value.String("true"))

  // Boolean to Integer
  value.convert_to(value.Boolean(False), "Integer")
  |> should.be_ok
  |> should.equal(value.Integer(0))

  value.convert_to(value.Boolean(True), "Integer")
  |> should.be_ok
  |> should.equal(value.Integer(1))

  // Same type
  value.convert_to(value.String("test"), "String")
  |> should.be_ok
  |> should.equal(value.String("test"))

  // Invalid conversion
  value.convert_to(value.String("not-a-number"), "Integer")
  |> should.be_error
}

// Collection utility tests

pub fn collection_has_uniform_type_test() {
  // Empty collection
  value.collection_has_uniform_type([])
  |> should.be_true

  // Single element
  value.collection_has_uniform_type([value.String("test")])
  |> should.be_true

  // Uniform collection
  value.collection_has_uniform_type([value.String("a"), value.String("b")])
  |> should.be_true

  // Mixed types
  value.collection_has_uniform_type([value.String("a"), value.Integer(1)])
  |> should.be_false
}

pub fn filter_nulls_test() {
  let collection = [
    value.String("test"),
    value.Null,
    value.String("value"),
    value.Empty,
  ]
  let result = value.filter_nulls(collection)
  result
  |> should.equal([value.String("test"), value.String("value")])
}

pub fn has_nulls_test() {
  value.has_nulls([value.String("test"), value.Null])
  |> should.be_true

  value.has_nulls([value.String("test"), value.Empty])
  |> should.be_true

  value.has_nulls([value.String("test"), value.String("value")])
  |> should.be_false
}

// JSON integration tests

pub fn from_simple_json_test() {
  // Boolean
  fhir_json.JsonBool(True)
  |> fhir_json.from_simple_json
  |> should.equal(value.Boolean(True))

  // String
  fhir_json.JsonString("test")
  |> fhir_json.from_simple_json
  |> should.equal(value.String("test"))

  // Integer
  fhir_json.JsonInt(42)
  |> fhir_json.from_simple_json
  |> should.equal(value.Integer(42))

  // Float
  fhir_json.JsonFloat(3.14)
  |> fhir_json.from_simple_json
  |> should.equal(value.Decimal(3.14))

  // Null
  fhir_json.JsonNull
  |> fhir_json.from_simple_json
  |> should.equal(value.Null)

  // Array
  fhir_json.JsonArray([fhir_json.JsonString("a"), fhir_json.JsonString("b")])
  |> fhir_json.from_simple_json
  |> should.equal(value.Array([value.String("a"), value.String("b")]))
}

pub fn to_simple_json_test() {
  // Boolean
  value.Boolean(True)
  |> fhir_json.to_simple_json
  |> fhir_json.simple_json_to_string
  |> should.equal("true")

  // String
  value.String("test")
  |> fhir_json.to_simple_json
  |> fhir_json.simple_json_to_string
  |> should.equal("\"test\"")

  // Integer
  value.Integer(42)
  |> fhir_json.to_simple_json
  |> fhir_json.simple_json_to_string
  |> should.equal("42")

  // Null
  value.Null
  |> fhir_json.to_simple_json
  |> fhir_json.simple_json_to_string
  |> should.equal("null")
}

pub fn create_patient_resource_test() {
  let patient = fhir_json.create_patient_resource(True, "John")

  case patient {
    value.Object(properties) -> {
      dict.get(properties, "active")
      |> should.be_ok
      |> should.equal(value.Boolean(True))

      dict.get(properties, "resourceType")
      |> should.be_ok
      |> should.equal(value.String("Patient"))
    }
    _ -> should.fail()
  }
}

pub fn extract_property_test() {
  let properties =
    dict.new()
    |> dict.insert("active", value.Boolean(True))
    |> dict.insert("name", value.String("John"))

  let resource = value.Object(properties)

  fhir_json.extract_property(resource, "active")
  |> should.be_ok
  |> should.equal(value.Boolean(True))

  fhir_json.extract_property(resource, "missing")
  |> should.be_error
}
