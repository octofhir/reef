import gleam/float
import gleam/int
import gleam/list
import gleam/string

pub type Expression {
  // Literals
  BooleanLiteral(value: Bool)
  StringLiteral(value: String)
  IntegerLiteral(value: Int)
  DecimalLiteral(value: Float)
  DateLiteral(value: String)
  DateTimeLiteral(value: String)
  TimeLiteral(value: String)
  QuantityLiteral(value: Float, unit: String)

  // Collections
  EmptyCollection
  CollectionLiteral(items: List(Expression))

  // Identifiers and Path Navigation
  Identifier(name: String)
  PathExpression(base: Expression, path: String)
  IndexExpression(base: Expression, index: Expression)

  // Function Calls
  FunctionCall(name: String, arguments: List(Expression))
  // A function invoked on a focus collection: `focus.name(args)`. The focus is
  // the collection the function operates on; args stay unevaluated so lambda
  // functions (where/select/all) can evaluate them per item.
  MethodCall(focus: Expression, name: String, arguments: List(Expression))

  // Binary Operations
  // Mathematical
  Addition(left: Expression, right: Expression)
  Subtraction(left: Expression, right: Expression)
  Multiplication(left: Expression, right: Expression)
  Division(left: Expression, right: Expression)
  IntegerDivision(left: Expression, right: Expression)
  Modulo(left: Expression, right: Expression)

  // Comparison
  Equal(left: Expression, right: Expression)
  NotEqual(left: Expression, right: Expression)
  Equivalent(left: Expression, right: Expression)
  NotEquivalent(left: Expression, right: Expression)
  LessThan(left: Expression, right: Expression)
  LessThanOrEqual(left: Expression, right: Expression)
  GreaterThan(left: Expression, right: Expression)
  GreaterThanOrEqual(left: Expression, right: Expression)

  // Logical
  And(left: Expression, right: Expression)
  Or(left: Expression, right: Expression)
  Xor(left: Expression, right: Expression)
  Implies(left: Expression, right: Expression)

  // String concatenation (empty operands treated as "")
  Concatenate(left: Expression, right: Expression)

  // Environment variable reference: %name
  VariableRef(name: String)

  // String/Collection operations
  Union(left: Expression, right: Expression)
  Contains(left: Expression, right: Expression)
  In(left: Expression, right: Expression)

  // Type operations
  Is(expression: Expression, type_name: String)
  As(expression: Expression, type_name: String)

  // Unary Operations
  UnaryMinus(expression: Expression)
  UnaryPlus(expression: Expression)
  Not(expression: Expression)

  // Parenthesized expression for precedence
  Parenthesized(expression: Expression)
}

pub type BinaryOperator {
  // Mathematical
  Add
  Subtract
  Multiply
  Divide
  Div
  Mod

  // Comparison
  Eq
  Ne
  Equiv
  NotEquiv
  Lt
  Le
  Gt
  Ge

  // Logical
  AndOp
  OrOp
  XorOp
  ImpliesOp

  // String/Collection
  ConcatOp
  UnionOp
  ContainsOp
  InOp

  // Type
  IsOp
  AsOp
}

pub type UnaryOperator {
  Plus
  Minus
  NotOp
}

pub fn binary_op_precedence(op: BinaryOperator) -> Int {
  case op {
    // Multiplicative (highest precedence for binary ops)
    Multiply | Divide | Div | Mod -> 12

    // Additive + string concatenation
    Add | Subtract | ConcatOp -> 11

    // Type operators
    IsOp | AsOp -> 10

    // Union
    UnionOp -> 10

    // Relational
    Lt | Le | Gt | Ge -> 9

    // Equality
    Eq | Ne | Equiv | NotEquiv -> 8

    // Membership
    InOp | ContainsOp -> 7

    // Logical AND
    AndOp -> 6

    // Logical XOR
    XorOp -> 5

    // Logical OR
    OrOp -> 4

    // Implication (lowest precedence)
    ImpliesOp -> 3
  }
}

pub fn unary_op_precedence(op: UnaryOperator) -> Int {
  case op {
    Plus | Minus | NotOp -> 13
    // Higher than binary ops
  }
}

pub fn is_right_associative(op: BinaryOperator) -> Bool {
  case op {
    ImpliesOp -> True
    _ -> False
  }
}

pub fn expression_to_string(expr: Expression) -> String {
  case expr {
    BooleanLiteral(value) ->
      case value {
        True -> "true"
        False -> "false"
      }
    StringLiteral(value) -> "'" <> value <> "'"
    IntegerLiteral(value) -> int.to_string(value)
    DecimalLiteral(value) -> float.to_string(value)
    DateLiteral(value) -> "@" <> value
    DateTimeLiteral(value) -> "@" <> value
    TimeLiteral(value) -> "@" <> value
    QuantityLiteral(value, unit) -> float.to_string(value) <> " " <> unit

    EmptyCollection -> "{}"
    CollectionLiteral(items) -> {
      let item_strings = list.map(items, expression_to_string)
      "{" <> string.join(item_strings, ", ") <> "}"
    }

    Identifier(name) -> name
    PathExpression(base, path) -> expression_to_string(base) <> "." <> path
    IndexExpression(base, index) ->
      expression_to_string(base) <> "[" <> expression_to_string(index) <> "]"

    FunctionCall(name, arguments) -> {
      let arg_strings = list.map(arguments, expression_to_string)
      name <> "(" <> string.join(arg_strings, ", ") <> ")"
    }
    MethodCall(focus, name, arguments) -> {
      let arg_strings = list.map(arguments, expression_to_string)
      expression_to_string(focus)
      <> "."
      <> name
      <> "("
      <> string.join(arg_strings, ", ")
      <> ")"
    }

    // Binary operations
    Addition(left, right) ->
      "("
      <> expression_to_string(left)
      <> " + "
      <> expression_to_string(right)
      <> ")"
    Subtraction(left, right) ->
      "("
      <> expression_to_string(left)
      <> " - "
      <> expression_to_string(right)
      <> ")"
    Multiplication(left, right) ->
      "("
      <> expression_to_string(left)
      <> " * "
      <> expression_to_string(right)
      <> ")"
    Division(left, right) ->
      "("
      <> expression_to_string(left)
      <> " / "
      <> expression_to_string(right)
      <> ")"
    IntegerDivision(left, right) ->
      "("
      <> expression_to_string(left)
      <> " div "
      <> expression_to_string(right)
      <> ")"
    Modulo(left, right) ->
      "("
      <> expression_to_string(left)
      <> " mod "
      <> expression_to_string(right)
      <> ")"

    Equal(left, right) ->
      "("
      <> expression_to_string(left)
      <> " = "
      <> expression_to_string(right)
      <> ")"
    Equivalent(left, right) ->
      "("
      <> expression_to_string(left)
      <> " ~ "
      <> expression_to_string(right)
      <> ")"
    NotEquivalent(left, right) ->
      "("
      <> expression_to_string(left)
      <> " !~ "
      <> expression_to_string(right)
      <> ")"
    NotEqual(left, right) ->
      "("
      <> expression_to_string(left)
      <> " != "
      <> expression_to_string(right)
      <> ")"
    LessThan(left, right) ->
      "("
      <> expression_to_string(left)
      <> " < "
      <> expression_to_string(right)
      <> ")"
    LessThanOrEqual(left, right) ->
      "("
      <> expression_to_string(left)
      <> " <= "
      <> expression_to_string(right)
      <> ")"
    GreaterThan(left, right) ->
      "("
      <> expression_to_string(left)
      <> " > "
      <> expression_to_string(right)
      <> ")"
    GreaterThanOrEqual(left, right) ->
      "("
      <> expression_to_string(left)
      <> " >= "
      <> expression_to_string(right)
      <> ")"

    And(left, right) ->
      "("
      <> expression_to_string(left)
      <> " and "
      <> expression_to_string(right)
      <> ")"
    Or(left, right) ->
      "("
      <> expression_to_string(left)
      <> " or "
      <> expression_to_string(right)
      <> ")"
    Xor(left, right) ->
      "("
      <> expression_to_string(left)
      <> " xor "
      <> expression_to_string(right)
      <> ")"
    Implies(left, right) ->
      "("
      <> expression_to_string(left)
      <> " implies "
      <> expression_to_string(right)
      <> ")"

    Concatenate(left, right) ->
      "("
      <> expression_to_string(left)
      <> " & "
      <> expression_to_string(right)
      <> ")"
    VariableRef(name) -> "%" <> name
    Union(left, right) ->
      "("
      <> expression_to_string(left)
      <> " | "
      <> expression_to_string(right)
      <> ")"
    Contains(left, right) ->
      "("
      <> expression_to_string(left)
      <> " contains "
      <> expression_to_string(right)
      <> ")"
    In(left, right) ->
      "("
      <> expression_to_string(left)
      <> " in "
      <> expression_to_string(right)
      <> ")"

    Is(expression, type_name) ->
      "(" <> expression_to_string(expression) <> " is " <> type_name <> ")"
    As(expression, type_name) ->
      "(" <> expression_to_string(expression) <> " as " <> type_name <> ")"

    // Unary operations
    UnaryMinus(expression) -> "-" <> expression_to_string(expression)
    UnaryPlus(expression) -> "+" <> expression_to_string(expression)
    Not(expression) -> "not " <> expression_to_string(expression)

    Parenthesized(expression) -> "(" <> expression_to_string(expression) <> ")"
  }
}
