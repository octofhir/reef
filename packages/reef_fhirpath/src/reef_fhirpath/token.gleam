import gleam/string

pub type Token {
  // Literals
  Boolean(value: Bool)
  String(value: String)
  Integer(value: Int)
  Decimal(value: Float)
  Date(value: String)
  DateTime(value: String)
  Time(value: String)
  Quantity(value: Float, unit: String)

  // Identifiers and Keywords
  Identifier(name: String)
  // Environment variable reference: %name
  Variable(name: String)

  // Operators - Mathematical
  Plus
  Minus
  Multiply
  Divide
  Div
  Mod

  // Operators - Comparison
  Equal
  NotEqual
  Equivalent
  NotEquivalent
  LessThan
  LessThanOrEqual
  GreaterThan
  GreaterThanOrEqual

  // Operators - Logical
  And
  Or
  Xor
  Implies
  Not

  // Operators - String concatenation
  Ampersand

  // Operators - Collection
  Pipe

  // Operators - String matching
  Contains
  In

  // Operators - Type
  Is
  As

  // Punctuation
  Dot
  LeftParen
  RightParen
  LeftBracket
  RightBracket
  LeftBrace
  RightBrace
  Comma

  // Special
  EndOfFile
  Whitespace
  Comment(content: String)
}

pub type TokenPosition {
  TokenPosition(line: Int, column: Int, offset: Int)
}

pub type TokenWithPosition {
  TokenWithPosition(token: Token, position: TokenPosition)
}

pub fn token_to_string(token: Token) -> String {
  case token {
    Boolean(value) ->
      case value {
        True -> "true"
        False -> "false"
      }
    String(value) -> "'" <> value <> "'"
    Integer(value) -> string.inspect(value)
    Decimal(value) -> string.inspect(value)
    Date(value) -> "@" <> value
    DateTime(value) -> "@" <> value
    Time(value) -> "@" <> value
    Quantity(value, unit) -> string.inspect(value) <> " " <> unit
    Identifier(name) -> name
    Variable(name) -> "%" <> name
    Ampersand -> "&"
    Plus -> "+"
    Minus -> "-"
    Multiply -> "*"
    Divide -> "/"
    Div -> "div"
    Mod -> "mod"
    Equal -> "="
    NotEqual -> "!="
    Equivalent -> "~"
    NotEquivalent -> "!~"
    LessThan -> "<"
    LessThanOrEqual -> "<="
    GreaterThan -> ">"
    GreaterThanOrEqual -> ">="
    And -> "and"
    Or -> "or"
    Xor -> "xor"
    Implies -> "implies"
    Not -> "not"
    Pipe -> "|"
    Contains -> "contains"
    In -> "in"
    Is -> "is"
    As -> "as"
    Dot -> "."
    LeftParen -> "("
    RightParen -> ")"
    LeftBracket -> "["
    RightBracket -> "]"
    LeftBrace -> "{"
    RightBrace -> "}"
    Comma -> ","
    EndOfFile -> "<EOF>"
    Whitespace -> "<WS>"
    Comment(content) -> "//" <> content
  }
}
