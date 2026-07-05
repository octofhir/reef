//// reef_fhirpath — public API for the FHIRPath core library.
////
//// Thin re-export surface over the internal modules so downstream packages
//// (e.g. reef_cli) depend on a stable entry point instead of reaching into
//// `reef_fhirpath/parser`, `reef_fhirpath/evaluator`, etc. directly.

import reef_fhirpath/ast.{type Expression}
import reef_fhirpath/evaluator.{type EvaluatorResult}
import reef_fhirpath/model.{type ModelProvider}
import reef_fhirpath/parser.{type ParseError}
import reef_fhirpath/token.{type TokenWithPosition}
import reef_fhirpath/tokenizer.{type TokenizeError}
import reef_fhirpath/value.{type FhirValue}

/// Tokenize a FHIRPath expression into positioned tokens.
pub fn tokenize(
  input: String,
) -> Result(List(TokenWithPosition), TokenizeError) {
  tokenizer.tokenize(input)
}

/// Parse a FHIRPath expression string into an AST.
pub fn parse(input: String) -> Result(Expression, ParseError) {
  parser.parse_expression(input)
}

/// Evaluate a FHIRPath expression string against a FHIR value.
pub fn evaluate(expression: String, data: FhirValue) -> EvaluatorResult {
  evaluator.evaluate_with_data(expression, data)
}

/// Evaluate against `data` using `provider` for type-aware navigation
/// (choice types, declared primitive types, `is`/`as`/`ofType`).
pub fn evaluate_with_model(
  expression: String,
  data: FhirValue,
  provider: ModelProvider,
) -> EvaluatorResult {
  evaluator.evaluate_with_model(expression, data, provider)
}
