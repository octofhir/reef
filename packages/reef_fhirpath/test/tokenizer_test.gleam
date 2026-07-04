import gleeunit
import gleeunit/should
import reef_fhirpath/token
import reef_fhirpath/tokenizer

pub fn main() {
  gleeunit.main()
}

pub fn tokenize_simple_identifier_test() {
  let input = "name"
  let result = tokenizer.tokenize(input)

  case result {
    Ok([
      token.TokenWithPosition(token.Identifier("name"), _),
      token.TokenWithPosition(token.EndOfFile, _),
    ]) -> should.be_true(True)
    _ -> should.fail()
  }
}

pub fn tokenize_boolean_literals_test() {
  let input = "true false"
  let result = tokenizer.tokenize(input)

  case result {
    Ok([
      token.TokenWithPosition(token.Boolean(True), _),
      token.TokenWithPosition(token.Boolean(False), _),
      token.TokenWithPosition(token.EndOfFile, _),
    ]) -> should.be_true(True)
    _ -> should.fail()
  }
}

pub fn tokenize_string_literal_test() {
  let input = "'hello world'"
  let result = tokenizer.tokenize(input)

  case result {
    Ok([
      token.TokenWithPosition(token.String("hello world"), _),
      token.TokenWithPosition(token.EndOfFile, _),
    ]) -> should.be_true(True)
    _ -> should.fail()
  }
}

pub fn tokenize_numbers_test() {
  let input = "42 3.14"
  let result = tokenizer.tokenize(input)

  case result {
    Ok([
      token.TokenWithPosition(token.Integer(42), _),
      token.TokenWithPosition(token.Decimal(3.14), _),
      token.TokenWithPosition(token.EndOfFile, _),
    ]) -> should.be_true(True)
    _ -> should.fail()
  }
}

pub fn tokenize_operators_test() {
  let input = "+ - * / = != < <= > >= and or"
  let result = tokenizer.tokenize(input)

  case result {
    Ok([
      token.TokenWithPosition(token.Plus, _),
      token.TokenWithPosition(token.Minus, _),
      token.TokenWithPosition(token.Multiply, _),
      token.TokenWithPosition(token.Divide, _),
      token.TokenWithPosition(token.Equal, _),
      token.TokenWithPosition(token.NotEqual, _),
      token.TokenWithPosition(token.LessThan, _),
      token.TokenWithPosition(token.LessThanOrEqual, _),
      token.TokenWithPosition(token.GreaterThan, _),
      token.TokenWithPosition(token.GreaterThanOrEqual, _),
      token.TokenWithPosition(token.And, _),
      token.TokenWithPosition(token.Or, _),
      token.TokenWithPosition(token.EndOfFile, _),
    ]) -> should.be_true(True)
    _ -> should.fail()
  }
}
