import gleam/float
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import reef_fhirpath/token.{
  type Token, type TokenPosition, type TokenWithPosition,
}

pub type TokenizeError {
  UnexpectedCharacter(char: String, position: TokenPosition)
  InvalidNumber(text: String, position: TokenPosition)
  UnterminatedString(position: TokenPosition)
  InvalidDate(text: String, position: TokenPosition)
}

pub fn tokenize(
  input: String,
) -> Result(List(TokenWithPosition), TokenizeError) {
  tokenize_helper(input, 0, 1, 1, [])
}

fn tokenize_helper(
  input: String,
  pos: Int,
  line: Int,
  col: Int,
  acc: List(TokenWithPosition),
) -> Result(List(TokenWithPosition), TokenizeError) {
  case string.slice(input, pos, 1) {
    "" ->
      Ok(
        list.reverse([
          token.TokenWithPosition(
            token.EndOfFile,
            token.TokenPosition(line, col, pos),
          ),
          ..acc
        ]),
      )

    // Skip whitespace
    " " | "\t" -> tokenize_helper(input, pos + 1, line, col + 1, acc)
    "\n" -> tokenize_helper(input, pos + 1, line + 1, 1, acc)
    "\r" -> tokenize_helper(input, pos + 1, line, col, acc)

    // Single character tokens
    "+" -> {
      let tok =
        token.TokenWithPosition(token.Plus, token.TokenPosition(line, col, pos))
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "-" -> {
      let tok =
        token.TokenWithPosition(
          token.Minus,
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "*" -> {
      let tok =
        token.TokenWithPosition(
          token.Multiply,
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "/" -> {
      let tok =
        token.TokenWithPosition(
          token.Divide,
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "|" -> {
      let tok =
        token.TokenWithPosition(token.Pipe, token.TokenPosition(line, col, pos))
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "=" -> {
      let tok =
        token.TokenWithPosition(
          token.Equal,
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "<" -> {
      case string.slice(input, pos + 1, 1) {
        "=" -> {
          let tok =
            token.TokenWithPosition(
              token.LessThanOrEqual,
              token.TokenPosition(line, col, pos),
            )
          tokenize_helper(input, pos + 2, line, col + 2, [tok, ..acc])
        }
        _ -> {
          let tok =
            token.TokenWithPosition(
              token.LessThan,
              token.TokenPosition(line, col, pos),
            )
          tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
        }
      }
    }
    ">" -> {
      case string.slice(input, pos + 1, 1) {
        "=" -> {
          let tok =
            token.TokenWithPosition(
              token.GreaterThanOrEqual,
              token.TokenPosition(line, col, pos),
            )
          tokenize_helper(input, pos + 2, line, col + 2, [tok, ..acc])
        }
        _ -> {
          let tok =
            token.TokenWithPosition(
              token.GreaterThan,
              token.TokenPosition(line, col, pos),
            )
          tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
        }
      }
    }
    "!" -> {
      case string.slice(input, pos + 1, 1) {
        "=" -> {
          let tok =
            token.TokenWithPosition(
              token.NotEqual,
              token.TokenPosition(line, col, pos),
            )
          tokenize_helper(input, pos + 2, line, col + 2, [tok, ..acc])
        }
        _ ->
          Error(UnexpectedCharacter("!", token.TokenPosition(line, col, pos)))
      }
    }
    "." -> {
      let tok =
        token.TokenWithPosition(token.Dot, token.TokenPosition(line, col, pos))
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "(" -> {
      let tok =
        token.TokenWithPosition(
          token.LeftParen,
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    ")" -> {
      let tok =
        token.TokenWithPosition(
          token.RightParen,
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "[" -> {
      let tok =
        token.TokenWithPosition(
          token.LeftBracket,
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "]" -> {
      let tok =
        token.TokenWithPosition(
          token.RightBracket,
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "{" -> {
      let tok =
        token.TokenWithPosition(
          token.LeftBrace,
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "}" -> {
      let tok =
        token.TokenWithPosition(
          token.RightBrace,
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "," -> {
      let tok =
        token.TokenWithPosition(
          token.Comma,
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }

    // String literals
    "'" -> tokenize_string(input, pos, line, col, acc)

    // Numbers
    "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" ->
      tokenize_number(input, pos, line, col, acc)

    // Identifiers and keywords
    char -> {
      case is_alpha(char) || char == "_" {
        True -> tokenize_identifier(input, pos, line, col, acc)
        False ->
          Error(UnexpectedCharacter(char, token.TokenPosition(line, col, pos)))
      }
    }
  }
}

fn tokenize_string(
  input: String,
  start_pos: Int,
  line: Int,
  col: Int,
  acc: List(TokenWithPosition),
) -> Result(List(TokenWithPosition), TokenizeError) {
  let #(content, end_pos) = read_string_content(input, start_pos + 1, "")
  case string.slice(input, end_pos, 1) {
    "'" -> {
      let tok =
        token.TokenWithPosition(
          token.String(content),
          token.TokenPosition(line, col, start_pos),
        )
      tokenize_helper(
        input,
        end_pos + 1,
        line,
        col + { end_pos - start_pos + 1 },
        [tok, ..acc],
      )
    }
    _ -> Error(UnterminatedString(token.TokenPosition(line, col, start_pos)))
  }
}

fn read_string_content(input: String, pos: Int, acc: String) -> #(String, Int) {
  case string.slice(input, pos, 1) {
    "'" -> #(acc, pos)
    "\\" -> {
      case string.slice(input, pos + 1, 1) {
        "'" -> read_string_content(input, pos + 2, acc <> "'")
        "\\" -> read_string_content(input, pos + 2, acc <> "\\")
        "n" -> read_string_content(input, pos + 2, acc <> "\n")
        "t" -> read_string_content(input, pos + 2, acc <> "\t")
        "r" -> read_string_content(input, pos + 2, acc <> "\r")
        char -> read_string_content(input, pos + 2, acc <> char)
      }
    }
    "" -> #(acc, pos)
    char -> read_string_content(input, pos + 1, acc <> char)
  }
}

fn tokenize_number(
  input: String,
  start_pos: Int,
  line: Int,
  col: Int,
  acc: List(TokenWithPosition),
) -> Result(List(TokenWithPosition), TokenizeError) {
  let #(digits, pos_after_digits) = read_digits(input, start_pos)

  case string.slice(input, pos_after_digits, 1) {
    "." -> {
      let #(decimal_digits, final_pos) =
        read_digits(input, pos_after_digits + 1)
      let full_number = digits <> "." <> decimal_digits

      case float.parse(full_number) {
        Ok(value) -> {
          let tok =
            token.TokenWithPosition(
              token.Decimal(value),
              token.TokenPosition(line, col, start_pos),
            )
          tokenize_helper(
            input,
            final_pos,
            line,
            col + { final_pos - start_pos },
            [tok, ..acc],
          )
        }
        Error(_) ->
          Error(InvalidNumber(
            full_number,
            token.TokenPosition(line, col, start_pos),
          ))
      }
    }
    _ -> {
      case int.parse(digits) {
        Ok(value) -> {
          let tok =
            token.TokenWithPosition(
              token.Integer(value),
              token.TokenPosition(line, col, start_pos),
            )
          tokenize_helper(
            input,
            pos_after_digits,
            line,
            col + { pos_after_digits - start_pos },
            [tok, ..acc],
          )
        }
        Error(_) ->
          Error(InvalidNumber(digits, token.TokenPosition(line, col, start_pos)))
      }
    }
  }
}

fn read_digits(input: String, start_pos: Int) -> #(String, Int) {
  read_while(input, start_pos, is_digit)
}

fn tokenize_identifier(
  input: String,
  start_pos: Int,
  line: Int,
  col: Int,
  acc: List(TokenWithPosition),
) -> Result(List(TokenWithPosition), TokenizeError) {
  let #(content, end_pos) =
    read_while(input, start_pos, fn(c) { is_alphanumeric(c) || c == "_" })

  let token_type = case content {
    "true" -> token.Boolean(True)
    "false" -> token.Boolean(False)
    "and" -> token.And
    "or" -> token.Or
    "xor" -> token.Xor
    "implies" -> token.Implies
    "not" -> token.Not
    "div" -> token.Div
    "mod" -> token.Mod
    "is" -> token.Is
    "as" -> token.As
    "in" -> token.In
    "contains" -> token.Contains
    _ -> token.Identifier(content)
  }

  let tok =
    token.TokenWithPosition(
      token_type,
      token.TokenPosition(line, col, start_pos),
    )
  tokenize_helper(input, end_pos, line, col + { end_pos - start_pos }, [
    tok,
    ..acc
  ])
}

fn read_while(
  input: String,
  start_pos: Int,
  predicate: fn(String) -> Bool,
) -> #(String, Int) {
  read_while_helper(input, start_pos, start_pos, predicate, "")
}

fn read_while_helper(
  input: String,
  pos: Int,
  start_pos: Int,
  predicate: fn(String) -> Bool,
  acc: String,
) -> #(String, Int) {
  case string.slice(input, pos, 1) {
    char -> {
      case char == "" {
        True -> #(acc, pos)
        False -> {
          case predicate(char) {
            True ->
              read_while_helper(
                input,
                pos + 1,
                start_pos,
                predicate,
                acc <> char,
              )
            False -> #(acc, pos)
          }
        }
      }
    }
  }
}

fn is_digit(char: String) -> Bool {
  case char {
    "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" -> True
    _ -> False
  }
}

fn is_alpha(char: String) -> Bool {
  case char {
    "a"
    | "b"
    | "c"
    | "d"
    | "e"
    | "f"
    | "g"
    | "h"
    | "i"
    | "j"
    | "k"
    | "l"
    | "m"
    | "n"
    | "o"
    | "p"
    | "q"
    | "r"
    | "s"
    | "t"
    | "u"
    | "v"
    | "w"
    | "x"
    | "y"
    | "z"
    | "A"
    | "B"
    | "C"
    | "D"
    | "E"
    | "F"
    | "G"
    | "H"
    | "I"
    | "J"
    | "K"
    | "L"
    | "M"
    | "N"
    | "O"
    | "P"
    | "Q"
    | "R"
    | "S"
    | "T"
    | "U"
    | "V"
    | "W"
    | "X"
    | "Y"
    | "Z" -> True
    _ -> False
  }
}

fn is_alphanumeric(char: String) -> Bool {
  is_alpha(char) || is_digit(char)
}
