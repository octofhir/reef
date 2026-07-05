import gleam/float
import gleam/int
import gleam/list
import gleam/string
import reef_fhirpath/token.{type TokenPosition, type TokenWithPosition}

pub type TokenizeError {
  UnexpectedCharacter(char: String, position: TokenPosition)
  InvalidNumber(text: String, position: TokenPosition)
  UnterminatedString(position: TokenPosition)
  InvalidDate(text: String, position: TokenPosition)
}

/// Opaque grapheme array (an Erlang tuple) giving O(1) positional access.
type Chars

@external(erlang, "fhirpath_ffi", "chars")
fn to_chars(input: String) -> Chars

@external(erlang, "fhirpath_ffi", "char_at")
fn char_at(chars: Chars, index: Int) -> String

@external(erlang, "fhirpath_ffi", "chars_slice")
fn chars_slice(chars: Chars, start: Int, len: Int) -> String

pub fn tokenize(
  input: String,
) -> Result(List(TokenWithPosition), TokenizeError) {
  tokenize_helper(to_chars(input), 0, 1, 1, [])
}

fn tokenize_helper(
  input: Chars,
  pos: Int,
  line: Int,
  col: Int,
  acc: List(TokenWithPosition),
) -> Result(List(TokenWithPosition), TokenizeError) {
  case char_at(input, pos) {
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

    // Date/DateTime/Time literals: @2015-01-01, @2015-01-01T10:00:00Z, @T14:30
    "@" -> tokenize_datetime(input, pos, line, col, acc)

    // Backtick-delimited identifier: `given`, FHIR.`Patient`
    "`" -> {
      let #(name, end_pos) = read_until_backtick(input, pos + 1, "")
      let tok =
        token.TokenWithPosition(
          token.Identifier(name),
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, end_pos, line, col + { end_pos - pos }, [
        tok,
        ..acc
      ])
    }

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
    "/" ->
      case char_at(input, pos + 1) {
        // `//` line comment — skip to end of line.
        "/" -> skip_line_comment(input, pos + 2, line, col, acc)
        // `/* … */` block comment.
        "*" -> skip_block_comment(input, pos + 2, line, col + 2, acc)
        _ -> {
          let tok =
            token.TokenWithPosition(
              token.Divide,
              token.TokenPosition(line, col, pos),
            )
          tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
        }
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
      case char_at(input, pos + 1) {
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
      case char_at(input, pos + 1) {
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
      case char_at(input, pos + 1) {
        "=" -> {
          let tok =
            token.TokenWithPosition(
              token.NotEqual,
              token.TokenPosition(line, col, pos),
            )
          tokenize_helper(input, pos + 2, line, col + 2, [tok, ..acc])
        }
        "~" -> {
          let tok =
            token.TokenWithPosition(
              token.NotEquivalent,
              token.TokenPosition(line, col, pos),
            )
          tokenize_helper(input, pos + 2, line, col + 2, [tok, ..acc])
        }
        _ ->
          Error(UnexpectedCharacter("!", token.TokenPosition(line, col, pos)))
      }
    }
    "~" -> {
      let tok =
        token.TokenWithPosition(
          token.Equivalent,
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "&" -> {
      let tok =
        token.TokenWithPosition(
          token.Ampersand,
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, pos + 1, line, col + 1, [tok, ..acc])
    }
    "%" -> {
      let #(name, end_pos) = read_while(input, pos + 1, is_identifier_char)
      let tok =
        token.TokenWithPosition(
          token.Variable(name),
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, end_pos, line, col + { end_pos - pos }, [
        tok,
        ..acc
      ])
    }
    // Special iteration variables: $this, $index, $total. Tokenised as a
    // Variable keeping the leading `$` so the evaluator can distinguish them
    // from `%`-prefixed environment variables.
    "$" -> {
      let #(name, end_pos) = read_while(input, pos + 1, is_identifier_char)
      let tok =
        token.TokenWithPosition(
          token.Variable("$" <> name),
          token.TokenPosition(line, col, pos),
        )
      tokenize_helper(input, end_pos, line, col + { end_pos - pos }, [
        tok,
        ..acc
      ])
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
  input: Chars,
  start_pos: Int,
  line: Int,
  col: Int,
  acc: List(TokenWithPosition),
) -> Result(List(TokenWithPosition), TokenizeError) {
  let #(content, end_pos) = read_string_content(input, start_pos + 1, "")
  case char_at(input, end_pos) {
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

fn read_string_content(input: Chars, pos: Int, acc: String) -> #(String, Int) {
  case char_at(input, pos) {
    "'" -> #(acc, pos)
    "\\" -> {
      case char_at(input, pos + 1) {
        "'" -> read_string_content(input, pos + 2, acc <> "'")
        "\"" -> read_string_content(input, pos + 2, acc <> "\"")
        "`" -> read_string_content(input, pos + 2, acc <> "`")
        "/" -> read_string_content(input, pos + 2, acc <> "/")
        "\\" -> read_string_content(input, pos + 2, acc <> "\\")
        "n" -> read_string_content(input, pos + 2, acc <> "\n")
        "t" -> read_string_content(input, pos + 2, acc <> "\t")
        "r" -> read_string_content(input, pos + 2, acc <> "\r")
        "f" -> read_string_content(input, pos + 2, acc <> "\u{000C}")
        "u" -> {
          let hex = chars_slice(input, pos + 2, 4)
          read_string_content(input, pos + 6, acc <> unicode_escape(hex))
        }
        char -> read_string_content(input, pos + 2, acc <> char)
      }
    }
    "" -> #(acc, pos)
    char -> read_string_content(input, pos + 1, acc <> char)
  }
}

/// Skip a `//` line comment up to (not including) the newline.
fn skip_line_comment(
  input: Chars,
  pos: Int,
  line: Int,
  col: Int,
  acc: List(TokenWithPosition),
) -> Result(List(TokenWithPosition), TokenizeError) {
  case char_at(input, pos) {
    "" -> tokenize_helper(input, pos, line, col, acc)
    "\n" -> tokenize_helper(input, pos, line, col, acc)
    _ -> skip_line_comment(input, pos + 1, line, col, acc)
  }
}

/// Skip a `/* … */` block comment, tracking newlines.
fn skip_block_comment(
  input: Chars,
  pos: Int,
  line: Int,
  col: Int,
  acc: List(TokenWithPosition),
) -> Result(List(TokenWithPosition), TokenizeError) {
  case char_at(input, pos) {
    "" -> tokenize_helper(input, pos, line, col, acc)
    "*" ->
      case char_at(input, pos + 1) {
        "/" -> tokenize_helper(input, pos + 2, line, col + 2, acc)
        _ -> skip_block_comment(input, pos + 1, line, col + 1, acc)
      }
    "\n" -> skip_block_comment(input, pos + 1, line + 1, 1, acc)
    _ -> skip_block_comment(input, pos + 1, line, col + 1, acc)
  }
}

/// Tokenize a `@`-prefixed date, dateTime or time literal. `start_pos` points
/// at the `@`. The value is stored without the `@` (and, for a time, without
/// the leading `T`), matching how FHIRPath renders these.
fn tokenize_datetime(
  input: Chars,
  start_pos: Int,
  line: Int,
  col: Int,
  acc: List(TokenWithPosition),
) -> Result(List(TokenWithPosition), TokenizeError) {
  let #(raw, end_pos) = read_datetime(input, start_pos + 1, "")
  let tok = case string.starts_with(raw, "T") {
    True -> token.Time(string.drop_start(raw, 1))
    False ->
      case string.contains(raw, "T") {
        True -> token.DateTime(raw)
        False -> token.Date(raw)
      }
  }
  tokenize_helper(input, end_pos, line, col + { end_pos - start_pos }, [
    token.TokenWithPosition(tok, token.TokenPosition(line, col, start_pos)),
    ..acc
  ])
}

/// Read the run of date/time characters. A `.` is only consumed as fractional
/// seconds when followed by a digit, so `@2015-01-01.method()` stops at the dot.
fn read_datetime(input: Chars, pos: Int, acc: String) -> #(String, Int) {
  let char = char_at(input, pos)
  case char {
    "" -> #(acc, pos)
    "." ->
      case is_digit(char_at(input, pos + 1)) {
        True -> read_datetime(input, pos + 1, acc <> ".")
        False -> #(acc, pos)
      }
    _ ->
      case is_datetime_char(char) {
        True -> read_datetime(input, pos + 1, acc <> char)
        False -> #(acc, pos)
      }
  }
}

/// Convert 4 hex digits (from `\uXXXX`) to the corresponding character. Falls
/// back to the literal text if the escape is malformed.
fn unicode_escape(hex: String) -> String {
  case int.base_parse(hex, 16) {
    Ok(code) ->
      case string.utf_codepoint(code) {
        Ok(cp) -> string.from_utf_codepoints([cp])
        Error(_) -> "\\u" <> hex
      }
    Error(_) -> "\\u" <> hex
  }
}

fn read_until_backtick(input: Chars, pos: Int, acc: String) -> #(String, Int) {
  case char_at(input, pos) {
    "" -> #(acc, pos)
    "`" -> #(acc, pos + 1)
    char -> read_until_backtick(input, pos + 1, acc <> char)
  }
}

fn is_identifier_char(char: String) -> Bool {
  is_alpha(char) || is_digit(char) || char == "_"
}

fn is_datetime_char(char: String) -> Bool {
  is_digit(char)
  || char == "-"
  || char == ":"
  || char == "T"
  || char == "+"
  || char == "Z"
}

fn tokenize_number(
  input: Chars,
  start_pos: Int,
  line: Int,
  col: Int,
  acc: List(TokenWithPosition),
) -> Result(List(TokenWithPosition), TokenizeError) {
  let #(digits, pos_after_digits) = read_digits(input, start_pos)

  // A `.` is only a decimal point when followed by a digit; otherwise it is a
  // path/method separator (e.g. `1.toString()`), so the number is an integer.
  let dot_is_decimal =
    char_at(input, pos_after_digits) == "."
    && is_digit(char_at(input, pos_after_digits + 1))

  case dot_is_decimal {
    True -> {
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
    False -> {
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

fn read_digits(input: Chars, start_pos: Int) -> #(String, Int) {
  read_while(input, start_pos, is_digit)
}

fn tokenize_identifier(
  input: Chars,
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
  input: Chars,
  start_pos: Int,
  predicate: fn(String) -> Bool,
) -> #(String, Int) {
  read_while_helper(input, start_pos, start_pos, predicate, "")
}

fn read_while_helper(
  input: Chars,
  pos: Int,
  start_pos: Int,
  predicate: fn(String) -> Bool,
  acc: String,
) -> #(String, Int) {
  case char_at(input, pos) {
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
