import gleam/io
import gleam/list
import gleam/string
import gleam/int
import gleam/option.{type Option, None, Some}
import token
import tokenizer
import parser
import ast

pub type Command {
  Help
  Evaluate(expression: String, data: Option(String))
  AstView(expression: String)
  TestRun(test_file: Option(String))
  TokenView(expression: String)
  Interactive
}

pub type CliArgs {
  CliArgs(command: Command, verbose: Bool)
}

pub fn main() {
  let args = parse_args()
  
  case args.command {
    Help -> show_help()
    Evaluate(expr, data) -> run_evaluate(expr, data, args.verbose)
    AstView(expr) -> run_ast_view(expr, args.verbose)
    TestRun(test_file) -> run_tests(test_file, args.verbose)
    TokenView(expr) -> run_token_view(expr, args.verbose)
    Interactive -> run_interactive()
  }
}

fn parse_args() -> CliArgs {
  // For now, default to interactive mode
  // TODO: Parse actual command line arguments
  CliArgs(Interactive, False)
}

fn show_help() {
  io.println("FHIRPath CLI - Advanced Expression Parser and Evaluator")
  io.println("")
  io.println("USAGE:")
  io.println("    fhirpath <SUBCOMMAND> [OPTIONS]")
  io.println("")
  io.println("SUBCOMMANDS:")
  io.println("    help              Show this help message")
  io.println("    evaluate <EXPR>   Evaluate FHIRPath expression against data")
  io.println("    ast <EXPR>        Show Abstract Syntax Tree for expression")
  io.println("    tokens <EXPR>     Show tokenization of expression")
  io.println("    test [FILE]       Run JSON test cases")
  io.println("    interactive       Start interactive mode (default)")
  io.println("")
  io.println("OPTIONS:")
  io.println("    --verbose, -v     Enable verbose output")
  io.println("    --data <FILE>     JSON data file for evaluation")
  io.println("    --help, -h        Show help information")
  io.println("")
  io.println("EXAMPLES:")
  io.println("    fhirpath ast \"Patient.name.given[0]\"")
  io.println("    fhirpath evaluate \"age > 18\" --data patient.json")
  io.println("    fhirpath test test-cases/basics.json")
  io.println("    fhirpath tokens \"name.where(use = 'official')\"")
}

fn run_evaluate(expression: String, data_file: Option(String), verbose: Bool) {
  io.println("🔍 FHIRPath Evaluation")
  io.println("Expression: " <> expression)
  
  case data_file {
    Some(file) -> io.println("Data: " <> file)
    None -> io.println("Data: <none provided>")
  }
  
  // Parse the expression
  case parser.parse_expression(expression) {
    Ok(ast_tree) -> {
      case verbose {
        True -> io.println("\n📊 AST: " <> ast.expression_to_string(ast_tree))
        False -> Nil
      }
      
      // TODO: Implement evaluator
      io.println("\n❌ Evaluator not yet implemented")
      io.println("   Will evaluate against FHIR data once evaluator is complete")
    }
    Error(err) -> {
      io.println("\n❌ Parse Error:")
      display_parse_error(err)
    }
  }
}

fn run_ast_view(expression: String, verbose: Bool) {
  io.println("🌳 Abstract Syntax Tree View")
  io.println("Expression: " <> expression)
  io.println("")
  
  // Tokenize first
  case tokenizer.tokenize(expression) {
    Ok(tokens) -> {
      case verbose {
        True -> {
          io.println("📋 Tokens:")
          display_tokens_detailed(tokens)
          io.println("")
        }
        False -> Nil
      }
      
      // Parse to AST
      case parser.parse_expression(expression) {
        Ok(ast_tree) -> {
          io.println("🌳 AST Structure:")
          display_ast_detailed(ast_tree, 0)
        }
        Error(err) -> {
          io.println("❌ Parse Error:")
          display_parse_error(err)
        }
      }
    }
    Error(err) -> {
      io.println("❌ Tokenization Error:")
      display_tokenize_error(err)
    }
  }
}

fn run_token_view(expression: String, verbose: Bool) {
  io.println("🔤 Token Analysis")
  io.println("Expression: " <> expression)
  io.println("")
  
  case tokenizer.tokenize(expression) {
    Ok(tokens) -> {
      io.println("✅ Tokenization successful")
      display_tokens_detailed(tokens)
      
      case verbose {
        True -> {
          io.println("")
          io.println("📊 Token Statistics:")
          let non_eof_tokens = list.filter(tokens, fn(t) {
            case t {
              token.TokenWithPosition(token.EndOfFile, _) -> False
              _ -> True
            }
          })
          io.println("  Total tokens: " <> int.to_string(list.length(non_eof_tokens)))
        }
        False -> Nil
      }
    }
    Error(err) -> {
      io.println("❌ Tokenization Error:")
      display_tokenize_error(err)
    }
  }
}

fn run_tests(test_file: Option(String), verbose: Bool) {
  io.println("🧪 JSON Test Case Runner")
  
  case test_file {
    Some(file) -> {
      io.println("Running test file: " <> file)
      // TODO: Implement JSON test runner
      io.println("❌ Test runner not yet implemented")
    }
    None -> {
      io.println("Running all test cases in test-cases/")
      // TODO: Implement full test suite runner
      io.println("❌ Test runner not yet implemented")
    }
  }
}

fn run_interactive() {
  io.println("🚀 FHIRPath Interactive CLI")
  io.println("============================")
  io.println("")
  io.println("Available modes:")
  io.println("  • Type expressions to see parsing results")
  io.println("  • Use 'help' for command help")
  io.println("  • Use 'quit' to exit")
  io.println("")
  
  // Test expressions of increasing complexity
  let test_expressions = [
    "'John'",
    "42", 
    "true",
    "name",
    "name.given",
    "name.given[0]",
    "age > 18",
    "name.given[0] = 'John'",
    "age > 18 and status = 'active'",
    "Patient.name.where(use = 'official')"
  ]
  
  io.println("📋 Demo: Testing sample expressions...")
  io.println("")
  
  test_expressions
  |> list.each(test_expression_interactive)
}

fn test_expression_interactive(expression: String) {
  io.println("➤ " <> expression)
  
  case parser.parse_expression(expression) {
    Ok(ast_tree) -> {
      io.println("  ✅ " <> ast.expression_to_string(ast_tree))
    }
    Error(_) -> {
      io.println("  ❌ Parse error")
    }
  }
}

fn display_tokens_detailed(tokens: List(token.TokenWithPosition)) {
  tokens
  |> list.each(fn(t) {
    case t {
      token.TokenWithPosition(tok, pos) -> {
        let token_str = token.token_to_string(tok)
        let pos_str = int.to_string(pos.line) <> ":" <> int.to_string(pos.column)
        io.println("  " <> token_str <> " @ " <> pos_str)
      }
    }
  })
}

fn display_ast_detailed(expr: ast.Expression, indent: Int) {
  let prefix = string.repeat("  ", indent)
  
  case expr {
    ast.StringLiteral(value) -> io.println(prefix <> "StringLiteral('" <> value <> "')")
    ast.IntegerLiteral(value) -> io.println(prefix <> "IntegerLiteral(" <> int.to_string(value) <> ")")
    ast.BooleanLiteral(value) -> {
      let val_str = case value { True -> "true" False -> "false" }
      io.println(prefix <> "BooleanLiteral(" <> val_str <> ")")
    }
    ast.Identifier(name) -> io.println(prefix <> "Identifier('" <> name <> "')")
    ast.PathExpression(base, path) -> {
      io.println(prefix <> "PathExpression:")
      let _ = display_ast_detailed(base, indent + 1)
      io.println(prefix <> "  path: '" <> path <> "'")
    }
    ast.Equal(left, right) -> {
      io.println(prefix <> "Equal:")
      let _ = display_ast_detailed(left, indent + 1)
      let _ = display_ast_detailed(right, indent + 1)
    }
    ast.GreaterThan(left, right) -> {
      io.println(prefix <> "GreaterThan:")
      let _ = display_ast_detailed(left, indent + 1) 
      let _ = display_ast_detailed(right, indent + 1)
    }
    ast.And(left, right) -> {
      io.println(prefix <> "And:")
      let _ = display_ast_detailed(left, indent + 1)
      let _ = display_ast_detailed(right, indent + 1)
    }
    ast.IndexExpression(base, index) -> {
      io.println(prefix <> "IndexExpression:")
      let _ = display_ast_detailed(base, indent + 1)
      io.println(prefix <> "  index:")
      let _ = display_ast_detailed(index, indent + 2)
    }
    ast.FunctionCall(name, args) -> {
      io.println(prefix <> "FunctionCall('" <> name <> "'):")
      let _ = args |> list.each(fn(arg) { let _ = display_ast_detailed(arg, indent + 1) Nil })
    }
    _ -> io.println(prefix <> "Other: " <> ast.expression_to_string(expr))
  }
}

fn display_parse_error(error: parser.ParseError) {
  case error {
    parser.UnexpectedToken(expected, actual, pos) ->
      io.println("  Expected " <> expected <> ", got " <> token.token_to_string(actual) <> " at line " <> int.to_string(pos.line) <> ", column " <> int.to_string(pos.column))
    parser.UnexpectedEndOfInput(expected) ->
      io.println("  Unexpected end of input, expected " <> expected)
    parser.InvalidExpression(message, pos) ->
      io.println("  " <> message <> " at line " <> int.to_string(pos.line) <> ", column " <> int.to_string(pos.column))
  }
}

fn display_tokenize_error(error: tokenizer.TokenizeError) {
  case error {
    tokenizer.UnexpectedCharacter(char, pos) ->
      io.println("  Unexpected character '" <> char <> "' at line " <> int.to_string(pos.line) <> ", column " <> int.to_string(pos.column))
    tokenizer.InvalidNumber(text, pos) ->
      io.println("  Invalid number '" <> text <> "' at line " <> int.to_string(pos.line) <> ", column " <> int.to_string(pos.column))
    tokenizer.UnterminatedString(pos) ->
      io.println("  Unterminated string at line " <> int.to_string(pos.line) <> ", column " <> int.to_string(pos.column))
    tokenizer.InvalidDate(text, pos) ->
      io.println("  Invalid date '" <> text <> "' at line " <> int.to_string(pos.line) <> ", column " <> int.to_string(pos.column))
  }
}