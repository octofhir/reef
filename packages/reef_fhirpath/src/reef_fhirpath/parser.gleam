import gleam/int
import gleam/list
import gleam/result
import reef_fhirpath/ast.{type BinaryOperator, type Expression}
import reef_fhirpath/token.{type Token, type TokenWithPosition}
import reef_fhirpath/tokenizer

pub type ParseError {
  UnexpectedToken(
    expected: String,
    actual: Token,
    position: token.TokenPosition,
  )
  UnexpectedEndOfInput(expected: String)
  InvalidExpression(message: String, position: token.TokenPosition)
}

pub type Parser {
  Parser(tokens: List(TokenWithPosition), current: Int)
}

pub fn new_parser(tokens: List(TokenWithPosition)) -> Parser {
  Parser(tokens: tokens, current: 0)
}

pub fn parse_expression(input: String) -> Result(Expression, ParseError) {
  use tokens <- result.try(
    tokenizer.tokenize(input)
    |> result.map_error(fn(err) {
      case err {
        tokenizer.UnexpectedCharacter(char, pos) ->
          UnexpectedToken("valid character", token.String(char), pos)
        tokenizer.InvalidNumber(text, pos) ->
          InvalidExpression("Invalid number: " <> text, pos)
        tokenizer.UnterminatedString(pos) ->
          InvalidExpression("Unterminated string literal", pos)
        tokenizer.InvalidDate(text, pos) ->
          InvalidExpression("Invalid date format: " <> text, pos)
      }
    }),
  )

  let parser = new_parser(tokens)
  parse_expression_with_precedence(parser, 0)
  |> result.map(fn(result) { result.0 })
}

fn parse_expression_with_precedence(
  parser: Parser,
  min_precedence: Int,
) -> Result(#(Expression, Parser), ParseError) {
  // Parse left side (prefix/primary expression)
  use #(primary, parser1) <- result.try(parse_primary(parser))

  // Allow postfix `.method()` / `[i]` chaining after any primary (literals,
  // parenthesized expressions), not just identifiers.
  use #(left, parser2) <- result.try(parse_postfix_continuation(
    parser1,
    primary,
  ))

  // Parse binary operators with precedence climbing
  parse_binary_operators(parser2, left, min_precedence)
}

fn parse_binary_operators(
  parser: Parser,
  left: Expression,
  min_precedence: Int,
) -> Result(#(Expression, Parser), ParseError) {
  case peek_token(parser) {
    Ok(token.TokenWithPosition(tok, _)) -> {
      case token_to_binary_operator(tok) {
        Ok(op) -> {
          let precedence = ast.binary_op_precedence(op)
          case precedence >= min_precedence {
            True -> {
              // Consume the operator
              let parser1 = advance(parser)

              // Determine next minimum precedence
              let next_min_prec = case ast.is_right_associative(op) {
                True -> precedence
                False -> precedence + 1
              }

              // Parse right side
              use #(right, parser2) <- result.try(
                parse_expression_with_precedence(parser1, next_min_prec),
              )

              // Create binary expression
              let binary_expr = binary_operator_to_expression(op, left, right)

              // Continue parsing more operators
              parse_binary_operators(parser2, binary_expr, min_precedence)
            }
            False -> Ok(#(left, parser))
          }
        }
        Error(_) -> Ok(#(left, parser))
      }
    }
    Error(_) -> Ok(#(left, parser))
  }
}

fn parse_primary(parser: Parser) -> Result(#(Expression, Parser), ParseError) {
  case peek_token(parser) {
    Ok(token.TokenWithPosition(tok, position)) -> {
      case tok {
        // Literals
        token.Boolean(value) -> {
          let expr = ast.BooleanLiteral(value)
          Ok(#(expr, advance(parser)))
        }

        token.String(value) -> {
          let expr = ast.StringLiteral(value)
          Ok(#(expr, advance(parser)))
        }

        token.Integer(value) ->
          parse_number_or_quantity(
            advance(parser),
            int.to_float(value),
            ast.IntegerLiteral(value),
          )

        token.Decimal(value) ->
          parse_number_or_quantity(
            advance(parser),
            value,
            ast.DecimalLiteral(value),
          )

        token.Date(value) -> {
          let expr = ast.DateLiteral(value)
          Ok(#(expr, advance(parser)))
        }

        token.DateTime(value) -> {
          let expr = ast.DateTimeLiteral(value)
          Ok(#(expr, advance(parser)))
        }

        token.Time(value) -> {
          let expr = ast.TimeLiteral(value)
          Ok(#(expr, advance(parser)))
        }

        token.Quantity(value, unit) -> {
          let expr = ast.QuantityLiteral(value, unit)
          Ok(#(expr, advance(parser)))
        }

        // Identifiers (including function calls and path expressions)
        token.Identifier(name) -> {
          let parser1 = advance(parser)
          parse_identifier_continuation(parser1, ast.Identifier(name))
        }

        // Environment variable reference: %name
        token.Variable(name) -> Ok(#(ast.VariableRef(name), advance(parser)))

        // Unary operators
        token.Plus -> {
          let parser1 = advance(parser)
          use #(expr, parser2) <- result.try(parse_expression_with_precedence(
            parser1,
            13,
          ))
          Ok(#(ast.UnaryPlus(expr), parser2))
        }

        token.Minus -> {
          let parser1 = advance(parser)
          use #(expr, parser2) <- result.try(parse_expression_with_precedence(
            parser1,
            13,
          ))
          Ok(#(ast.UnaryMinus(expr), parser2))
        }

        token.Not -> {
          let parser1 = advance(parser)
          use #(expr, parser2) <- result.try(parse_expression_with_precedence(
            parser1,
            13,
          ))
          Ok(#(ast.Not(expr), parser2))
        }

        // Parenthesized expressions
        token.LeftParen -> {
          let parser1 = advance(parser)
          use #(expr, parser2) <- result.try(parse_expression_with_precedence(
            parser1,
            0,
          ))
          use parser3 <- result.try(expect_token(parser2, token.RightParen))
          // Allow postfix `.method()` / `[i]` chaining after a parenthesized
          // expression, e.g. `(1 | 2).distinct()`.
          parse_postfix_continuation(parser3, ast.Parenthesized(expr))
        }

        // Collection literals
        token.LeftBrace -> {
          parse_collection_literal(parser)
        }

        _ -> Error(UnexpectedToken("expression", tok, position))
      }
    }
    Error(_) -> Error(UnexpectedEndOfInput("expression"))
  }
}

fn parse_identifier_continuation(
  parser: Parser,
  base: Expression,
) -> Result(#(Expression, Parser), ParseError) {
  case peek_token(parser) {
    Ok(token.TokenWithPosition(tok, _)) -> {
      case tok {
        // Function call
        token.LeftParen -> {
          let parser1 = advance(parser)
          use #(args, parser2) <- result.try(parse_argument_list(parser1))
          use parser3 <- result.try(expect_token(parser2, token.RightParen))

          let func_expr = make_call(base, args)
          parse_postfix_continuation(parser3, func_expr)
        }

        // Path expression
        token.Dot -> {
          let parser1 = advance(parser)
          case peek_token(parser1) {
            Ok(token.TokenWithPosition(tok2, pos)) ->
              case member_name(tok2) {
                Ok(name) -> {
                  let parser2 = advance(parser1)
                  let path_expr = ast.PathExpression(base, name)
                  parse_identifier_continuation(parser2, path_expr)
                }
                Error(_) -> Error(UnexpectedToken("identifier", tok2, pos))
              }
            Error(_) -> Error(UnexpectedEndOfInput("identifier"))
          }
        }

        // Index expression
        token.LeftBracket -> {
          let parser1 = advance(parser)
          use #(index_expr, parser2) <- result.try(
            parse_expression_with_precedence(parser1, 0),
          )
          use parser3 <- result.try(expect_token(parser2, token.RightBracket))
          let index_expr_result = ast.IndexExpression(base, index_expr)
          parse_postfix_continuation(parser3, index_expr_result)
        }

        _ -> Ok(#(base, parser))
      }
    }
    Error(_) -> Ok(#(base, parser))
  }
}

fn parse_postfix_continuation(
  parser: Parser,
  base: Expression,
) -> Result(#(Expression, Parser), ParseError) {
  case peek_token(parser) {
    Ok(token.TokenWithPosition(tok, _)) -> {
      case tok {
        // Function call - handle calls on any expression, not just identifiers
        token.LeftParen -> {
          let parser1 = advance(parser)
          use #(args, parser2) <- result.try(parse_argument_list(parser1))
          use parser3 <- result.try(expect_token(parser2, token.RightParen))

          let func_expr = make_call(base, args)
          parse_postfix_continuation(parser3, func_expr)
        }

        // Path expression
        token.Dot -> {
          let parser1 = advance(parser)
          case peek_token(parser1) {
            Ok(token.TokenWithPosition(tok2, pos)) ->
              case member_name(tok2) {
                Ok(name) -> {
                  let parser2 = advance(parser1)
                  let path_expr = ast.PathExpression(base, name)
                  parse_postfix_continuation(parser2, path_expr)
                }
                Error(_) -> Error(UnexpectedToken("identifier", tok2, pos))
              }
            Error(_) -> Error(UnexpectedEndOfInput("identifier"))
          }
        }

        // Index expression
        token.LeftBracket -> {
          let parser1 = advance(parser)
          use #(index_expr, parser2) <- result.try(
            parse_expression_with_precedence(parser1, 0),
          )
          use parser3 <- result.try(expect_token(parser2, token.RightBracket))
          let index_expr_result = ast.IndexExpression(base, index_expr)
          parse_postfix_continuation(parser3, index_expr_result)
        }

        _ -> Ok(#(base, parser))
      }
    }
    Error(_) -> Ok(#(base, parser))
  }
}

fn parse_collection_literal(
  parser: Parser,
) -> Result(#(Expression, Parser), ParseError) {
  let parser1 = advance(parser)
  // consume '{'

  case peek_token(parser1) {
    Ok(token.TokenWithPosition(token.RightBrace, _)) -> {
      let parser2 = advance(parser1)
      Ok(#(ast.EmptyCollection, parser2))
    }
    _ -> {
      use #(items, parser2) <- result.try(parse_expression_list(parser1))
      use parser3 <- result.try(expect_token(parser2, token.RightBrace))
      Ok(#(ast.CollectionLiteral(items), parser3))
    }
  }
}

fn parse_argument_list(
  parser: Parser,
) -> Result(#(List(Expression), Parser), ParseError) {
  case peek_token(parser) {
    Ok(token.TokenWithPosition(token.RightParen, _)) -> Ok(#([], parser))
    _ -> parse_expression_list(parser)
  }
}

fn parse_expression_list(
  parser: Parser,
) -> Result(#(List(Expression), Parser), ParseError) {
  use #(first_expr, parser1) <- result.try(parse_expression_with_precedence(
    parser,
    0,
  ))
  parse_expression_list_continuation(parser1, [first_expr])
}

fn parse_expression_list_continuation(
  parser: Parser,
  acc: List(Expression),
) -> Result(#(List(Expression), Parser), ParseError) {
  case peek_token(parser) {
    Ok(token.TokenWithPosition(token.Comma, _)) -> {
      let parser1 = advance(parser)
      use #(expr, parser2) <- result.try(parse_expression_with_precedence(
        parser1,
        0,
      ))
      parse_expression_list_continuation(parser2, [expr, ..acc])
    }
    _ -> Ok(#(list.reverse(acc), parser))
  }
}

// Helper functions
fn peek_token(parser: Parser) -> Result(TokenWithPosition, Nil) {
  case list.drop(parser.tokens, parser.current) {
    [token, ..] -> Ok(token)
    [] -> Error(Nil)
  }
}

fn advance(parser: Parser) -> Parser {
  Parser(tokens: parser.tokens, current: parser.current + 1)
}

fn expect_token(parser: Parser, expected: Token) -> Result(Parser, ParseError) {
  case peek_token(parser) {
    Ok(token.TokenWithPosition(actual, _)) -> {
      case token_equals(actual, expected) {
        True -> Ok(advance(parser))
        False ->
          Error(UnexpectedToken(
            token.token_to_string(expected),
            actual,
            token.TokenPosition(0, 0, 0),
          ))
      }
    }
    Error(_) -> Error(UnexpectedEndOfInput(token.token_to_string(expected)))
  }
}

fn token_equals(a: Token, b: Token) -> Bool {
  case a, b {
    token.RightParen, token.RightParen -> True
    token.RightBrace, token.RightBrace -> True
    token.RightBracket, token.RightBracket -> True
    token.Comma, token.Comma -> True
    _, _ -> False
  }
}

/// A number literal may be followed by a unit to form a quantity: a quoted
/// UCUM unit (`5 'mg'`) or a calendar-duration keyword (`5 days`). Otherwise it
/// is a plain number.
fn parse_number_or_quantity(
  parser: Parser,
  value: Float,
  plain: Expression,
) -> Result(#(Expression, Parser), ParseError) {
  case peek_token(parser) {
    Ok(token.TokenWithPosition(token.String(unit), _)) ->
      Ok(#(ast.QuantityLiteral(value, unit), advance(parser)))
    Ok(token.TokenWithPosition(token.Identifier(kw), _)) ->
      case is_calendar_unit(kw) {
        True -> Ok(#(ast.QuantityLiteral(value, kw), advance(parser)))
        False -> Ok(#(plain, parser))
      }
    _ -> Ok(#(plain, parser))
  }
}

fn is_calendar_unit(word: String) -> Bool {
  case word {
    "year"
    | "years"
    | "month"
    | "months"
    | "week"
    | "weeks"
    | "day"
    | "days"
    | "hour"
    | "hours"
    | "minute"
    | "minutes"
    | "second"
    | "seconds"
    | "millisecond"
    | "milliseconds" -> True
    _ -> False
  }
}

/// A member name after a `.` is normally an identifier, but several FHIRPath
/// function names (`contains`, `not`, `is`, `as`, …) tokenize as keywords. After
/// a dot these are member/method names, so accept them here.
fn member_name(tok: Token) -> Result(String, Nil) {
  case tok {
    token.Identifier(name) -> Ok(name)
    token.Contains -> Ok("contains")
    token.In -> Ok("in")
    token.Is -> Ok("is")
    token.As -> Ok("as")
    token.And -> Ok("and")
    token.Or -> Ok("or")
    token.Xor -> Ok("xor")
    token.Div -> Ok("div")
    token.Mod -> Ok("mod")
    token.Not -> Ok("not")
    _ -> Error(Nil)
  }
}

/// Build a call node from the expression preceding `(`. A path (`focus.name`)
/// becomes a MethodCall retaining its focus; a bare identifier becomes a
/// FunctionCall (operating on the current context).
fn make_call(base: Expression, args: List(Expression)) -> Expression {
  case base {
    ast.Identifier(name) -> ast.FunctionCall(name, args)
    ast.PathExpression(focus, name) -> ast.MethodCall(focus, name, args)
    _ -> ast.FunctionCall("unknown", args)
  }
}

fn token_to_binary_operator(tok: Token) -> Result(BinaryOperator, Nil) {
  case tok {
    token.Plus -> Ok(ast.Add)
    token.Minus -> Ok(ast.Subtract)
    token.Multiply -> Ok(ast.Multiply)
    token.Divide -> Ok(ast.Divide)
    token.Div -> Ok(ast.Div)
    token.Mod -> Ok(ast.Mod)
    token.Equal -> Ok(ast.Eq)
    token.NotEqual -> Ok(ast.Ne)
    token.Equivalent -> Ok(ast.Equiv)
    token.NotEquivalent -> Ok(ast.NotEquiv)
    token.LessThan -> Ok(ast.Lt)
    token.LessThanOrEqual -> Ok(ast.Le)
    token.GreaterThan -> Ok(ast.Gt)
    token.GreaterThanOrEqual -> Ok(ast.Ge)
    token.And -> Ok(ast.AndOp)
    token.Or -> Ok(ast.OrOp)
    token.Xor -> Ok(ast.XorOp)
    token.Implies -> Ok(ast.ImpliesOp)
    token.Ampersand -> Ok(ast.ConcatOp)
    token.Pipe -> Ok(ast.UnionOp)
    token.Contains -> Ok(ast.ContainsOp)
    token.In -> Ok(ast.InOp)
    token.Is -> Ok(ast.IsOp)
    token.As -> Ok(ast.AsOp)
    _ -> Error(Nil)
  }
}

fn binary_operator_to_expression(
  op: BinaryOperator,
  left: Expression,
  right: Expression,
) -> Expression {
  case op {
    ast.Add -> ast.Addition(left, right)
    ast.Subtract -> ast.Subtraction(left, right)
    ast.Multiply -> ast.Multiplication(left, right)
    ast.Divide -> ast.Division(left, right)
    ast.Div -> ast.IntegerDivision(left, right)
    ast.Mod -> ast.Modulo(left, right)
    ast.Eq -> ast.Equal(left, right)
    ast.Ne -> ast.NotEqual(left, right)
    ast.Equiv -> ast.Equivalent(left, right)
    ast.NotEquiv -> ast.NotEquivalent(left, right)
    ast.Lt -> ast.LessThan(left, right)
    ast.Le -> ast.LessThanOrEqual(left, right)
    ast.Gt -> ast.GreaterThan(left, right)
    ast.Ge -> ast.GreaterThanOrEqual(left, right)
    ast.AndOp -> ast.And(left, right)
    ast.OrOp -> ast.Or(left, right)
    ast.XorOp -> ast.Xor(left, right)
    ast.ImpliesOp -> ast.Implies(left, right)
    ast.ConcatOp -> ast.Concatenate(left, right)
    ast.UnionOp -> ast.Union(left, right)
    ast.ContainsOp -> ast.Contains(left, right)
    ast.InOp -> ast.In(left, right)
    ast.IsOp ->
      case right {
        ast.Identifier(type_name) -> ast.Is(left, type_name)
        _ -> ast.Is(left, "unknown")
      }
    ast.AsOp ->
      case right {
        ast.Identifier(type_name) -> ast.As(left, type_name)
        _ -> ast.As(left, "unknown")
      }
  }
}
