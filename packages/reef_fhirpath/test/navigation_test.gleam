import gleam/dict
import gleam/list
import gleeunit
import gleeunit/should
import reef_fhirpath/context
import reef_fhirpath/navigation
import reef_fhirpath/value

pub fn main() {
  gleeunit.main()
}

// Simple property access tests
pub fn simple_property_access_test() {
  let properties =
    dict.from_list([
      #("name", value.String("John")),
      #("age", value.Integer(30)),
    ])
  let object = value.Object(properties)

  // Test successful property access
  navigation.get_property(object, "name")
  |> should.be_ok
  |> should.equal([value.String("John")])

  // Test missing property returns empty
  navigation.get_property(object, "missing")
  |> should.be_ok
  |> should.equal([])
}

pub fn nested_object_access_test() {
  let inner_properties =
    dict.from_list([
      #("given", value.String("John")),
      #("family", value.String("Doe")),
    ])
  let inner_object = value.Object(inner_properties)

  let outer_properties = dict.from_list([#("name", inner_object)])
  let outer_object = value.Object(outer_properties)

  // Test nested navigation
  navigation.navigate_path(outer_object, "name")
  |> should.be_ok
  |> should.equal([inner_object])

  // Test dot-separated path navigation
  navigation.navigate_dot_path(outer_object, "name.given")
  |> should.be_ok
  |> should.equal([value.String("John")])
}

pub fn array_property_access_test() {
  let name1 =
    value.Object(
      dict.from_list([
        #("given", value.String("John")),
        #("family", value.String("Doe")),
      ]),
    )
  let name2 =
    value.Object(
      dict.from_list([
        #("given", value.String("Jane")),
        #("family", value.String("Smith")),
      ]),
    )

  let names_array = value.Array([name1, name2])

  // Test array property extraction
  navigation.get_property(names_array, "given")
  |> should.be_ok
  |> should.equal([value.String("John"), value.String("Jane")])
}

pub fn identifier_navigation_test() {
  let test_value = value.String("test")
  let ctx =
    context.new_context(test_value)
    |> context.with_iteration(test_value, 5)

  // Test $this identifier
  navigation.navigate_identifier("$this", ctx)
  |> should.be_ok
  |> should.equal([test_value])

  // Test $index identifier
  navigation.navigate_identifier("$index", ctx)
  |> should.be_ok
  |> should.equal([value.Integer(5)])
}

pub fn property_from_current_context_test() {
  let properties =
    dict.from_list([
      #("name", value.String("Patient")),
      #("active", value.Boolean(True)),
    ])
  let patient = value.Object(properties)
  let ctx = context.new_context(patient)

  // Test property access from current context
  navigation.navigate_identifier("name", ctx)
  |> should.be_ok
  |> should.equal([value.String("Patient")])

  navigation.navigate_identifier("active", ctx)
  |> should.be_ok
  |> should.equal([value.Boolean(True)])
}

pub fn polymorphic_property_test() {
  let properties =
    dict.from_list([
      #("valueString", value.String("text_value")),
      #("valueInteger", value.Integer(42)),
      #("otherProperty", value.String("other")),
    ])
  let object = value.Object(properties)

  // Test polymorphic property resolution
  navigation.resolve_polymorphic_property(object, "value[x]")
  |> should.be_ok
  |> fn(result) {
    // Should contain both valueString and valueInteger
    should.be_true(list.length(result) >= 2)
  }
}

pub fn fhir_resource_navigation_test() {
  let patient_properties =
    dict.from_list([
      #("id", value.String("patient-123")),
      #("resourceType", value.String("Patient")),
      #(
        "name",
        value.Array([
          value.Object(
            dict.from_list([
              #("given", value.Array([value.String("John")])),
              #("family", value.String("Doe")),
            ]),
          ),
        ]),
      ),
    ])
  let patient = value.Object(patient_properties)

  // Test FHIR resource ID access
  navigation.get_fhir_property(patient, "id")
  |> should.be_ok
  |> should.equal([value.String("patient-123")])

  // Test resource type access
  navigation.get_fhir_property(patient, "resourceType")
  |> should.be_ok
  |> should.equal([value.String("Patient")])

  // Test complex navigation through arrays
  navigation.navigate_dot_path(patient, "name.given")
  |> should.be_ok
  |> fn(result) {
    // Should extract given names from all name objects
    should.be_true(list.length(result) > 0)
  }
}

pub fn property_existence_test() {
  let properties =
    dict.from_list([
      #("name", value.String("John")),
      #("age", value.Integer(30)),
    ])
  let object = value.Object(properties)

  // Test property existence checks
  navigation.has_property(object, "name")
  |> should.be_true

  navigation.has_property(object, "missing")
  |> should.be_false

  // Test property names extraction (order may vary)
  let property_names = navigation.get_property_names(object)
  list.length(property_names) |> should.equal(2)
  list.contains(property_names, "name") |> should.be_true
  list.contains(property_names, "age") |> should.be_true
}

pub fn empty_path_navigation_test() {
  let test_value = value.String("test")

  // Empty path should return the value itself
  navigation.navigate_path(test_value, "")
  |> should.be_ok
  |> should.equal([test_value])
}

pub fn type_matching_test() {
  // Test polymorphic type suffix matching
  navigation.match_type_suffix("valueString", "String")
  |> should.be_true

  navigation.match_type_suffix("valueInteger", "String")
  |> should.be_false

  navigation.match_type_suffix("name", "String")
  |> should.be_false
}

pub fn collection_filtering_test() {
  let obj_with_prop =
    value.Object(dict.from_list([#("name", value.String("John"))]))
  let obj_without_prop =
    value.Object(dict.from_list([#("age", value.Integer(30))]))

  let collection = [obj_with_prop, obj_without_prop]

  // Test filtering by property existence
  navigation.navigate_where_has_property(collection, "name")
  |> should.equal([obj_with_prop])
}
