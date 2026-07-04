import gleeunit
import gleeunit/should
import reef_fhirpath/ast
import reef_fhirpath/parser

pub fn main() {
  gleeunit.main()
}

// Literal parsing tests
pub fn parse_string_literal_test() {
  let result = parser.parse_expression("'hello world'")
  result
  |> should.be_ok()
  |> should.equal(ast.StringLiteral("hello world"))
}

pub fn parse_integer_literal_test() {
  let result = parser.parse_expression("42")
  result
  |> should.be_ok()
  |> should.equal(ast.IntegerLiteral(42))
}

pub fn parse_decimal_literal_test() {
  let result = parser.parse_expression("3.14")
  result
  |> should.be_ok()
  |> should.equal(ast.DecimalLiteral(3.14))
}

pub fn parse_boolean_literals_test() {
  let true_result = parser.parse_expression("true")
  true_result
  |> should.be_ok()
  |> should.equal(ast.BooleanLiteral(True))

  let false_result = parser.parse_expression("false")
  false_result
  |> should.be_ok()
  |> should.equal(ast.BooleanLiteral(False))
}

// Identifier and path tests
pub fn parse_identifier_test() {
  let result = parser.parse_expression("name")
  result
  |> should.be_ok()
  |> should.equal(ast.Identifier("name"))
}

pub fn parse_path_expression_test() {
  let result = parser.parse_expression("name.given")
  result
  |> should.be_ok()
  |> should.equal(ast.PathExpression(ast.Identifier("name"), "given"))
}

pub fn parse_nested_path_test() {
  let result = parser.parse_expression("Patient.name.given")
  result
  |> should.be_ok()
  |> should.equal(ast.PathExpression(
    ast.PathExpression(ast.Identifier("Patient"), "name"),
    "given",
  ))
}

pub fn parse_index_expression_test() {
  let result = parser.parse_expression("name[0]")
  result
  |> should.be_ok()
  |> should.equal(ast.IndexExpression(
    ast.Identifier("name"),
    ast.IntegerLiteral(0),
  ))
}

pub fn parse_path_with_index_test() {
  let result = parser.parse_expression("name.given[0]")
  result
  |> should.be_ok()
  |> should.equal(ast.IndexExpression(
    ast.PathExpression(ast.Identifier("name"), "given"),
    ast.IntegerLiteral(0),
  ))
}

// Binary operator tests
pub fn parse_equality_test() {
  let result = parser.parse_expression("name = 'John'")
  result
  |> should.be_ok()
  |> should.equal(ast.Equal(ast.Identifier("name"), ast.StringLiteral("John")))
}

pub fn parse_comparison_test() {
  let result = parser.parse_expression("age > 18")
  result
  |> should.be_ok()
  |> should.equal(ast.GreaterThan(ast.Identifier("age"), ast.IntegerLiteral(18)))
}

pub fn parse_arithmetic_test() {
  let result = parser.parse_expression("age + 5")
  result
  |> should.be_ok()
  |> should.equal(ast.Addition(ast.Identifier("age"), ast.IntegerLiteral(5)))
}

pub fn parse_logical_and_test() {
  let result = parser.parse_expression("age > 18 and status = 'active'")
  result
  |> should.be_ok()
  |> should.equal(ast.And(
    ast.GreaterThan(ast.Identifier("age"), ast.IntegerLiteral(18)),
    ast.Equal(ast.Identifier("status"), ast.StringLiteral("active")),
  ))
}

// Precedence tests
pub fn parse_precedence_test() {
  let result = parser.parse_expression("2 + 3 * 4")
  result
  |> should.be_ok()
  |> should.equal(ast.Addition(
    ast.IntegerLiteral(2),
    ast.Multiplication(ast.IntegerLiteral(3), ast.IntegerLiteral(4)),
  ))
}

pub fn parse_parentheses_test() {
  let result = parser.parse_expression("(2 + 3) * 4")
  result
  |> should.be_ok()
  |> should.equal(ast.Multiplication(
    ast.Parenthesized(ast.Addition(ast.IntegerLiteral(2), ast.IntegerLiteral(3))),
    ast.IntegerLiteral(4),
  ))
}

// Unary operator tests
pub fn parse_unary_minus_test() {
  let result = parser.parse_expression("-42")
  result
  |> should.be_ok()
  |> should.equal(ast.UnaryMinus(ast.IntegerLiteral(42)))
}

pub fn parse_unary_not_test() {
  let result = parser.parse_expression("not active")
  result
  |> should.be_ok()
  |> should.equal(ast.Not(ast.Identifier("active")))
}

// Function call tests
pub fn parse_simple_function_call_test() {
  let result = parser.parse_expression("count()")
  result
  |> should.be_ok()
  |> should.equal(ast.FunctionCall("count", []))
}

pub fn parse_function_with_args_test() {
  let result = parser.parse_expression("substring('hello', 1)")
  result
  |> should.be_ok()
  |> should.equal(
    ast.FunctionCall("substring", [
      ast.StringLiteral("hello"),
      ast.IntegerLiteral(1),
    ]),
  )
}

pub fn parse_method_call_test() {
  let result = parser.parse_expression("name.where(use = 'official')")
  result
  |> should.be_ok()
  // A method call retains its focus expression.
  |> should.equal(
    ast.MethodCall(ast.Identifier("name"), "where", [
      ast.Equal(ast.Identifier("use"), ast.StringLiteral("official")),
    ]),
  )
}

// Complex expression tests
pub fn parse_complex_expression_test() {
  let result =
    parser.parse_expression("Patient.name.where(use = 'official').given[0]")
  result
  |> should.be_ok()
  // The AST structure will be complex but should parse without errors
}

pub fn parse_nested_function_calls_test() {
  let result = parser.parse_expression("name.select(given.first())")
  result
  |> should.be_ok()
  // Should parse function calls within function arguments
}

// Error handling tests
pub fn parse_invalid_expression_test() {
  let result = parser.parse_expression("name..")
  result
  |> should.be_error()
}

pub fn parse_unterminated_string_test() {
  let result = parser.parse_expression("'unterminated")
  result
  |> should.be_error()
}

pub fn parse_decimal_with_path_test() {
  // This is actually valid - parses as (42.3).14 (decimal literal with path)
  let result = parser.parse_expression("42.3.invalid")
  result
  |> should.be_ok()
  // Should parse as decimal 42.3 followed by path expression .invalid
}
