import gleeunit/should
import reef_fhirpath/operators
import reef_fhirpath/value

fn int(n: Int) {
  [value.Integer(n)]
}

fn dec(n: Float) {
  [value.Decimal(n)]
}

fn bool(b: Bool) {
  [value.Boolean(b)]
}

fn str(s: String) {
  [value.String(s)]
}

// --- arithmetic ---

pub fn arithmetic_test() {
  operators.apply_binary("add", int(1), int(1)) |> should.equal(Ok(int(2)))
  operators.apply_binary("subtract", int(5), int(3))
  |> should.equal(Ok(int(2)))
  operators.apply_binary("multiply", int(4), int(3))
  |> should.equal(Ok(int(12)))
  // division always yields a Decimal
  operators.apply_binary("divide", int(7), int(2))
  |> should.equal(Ok(dec(3.5)))
  operators.apply_binary("int_divide", int(7), int(2))
  |> should.equal(Ok(int(3)))
  operators.apply_binary("mod", int(7), int(2)) |> should.equal(Ok(int(1)))
}

pub fn arithmetic_promotes_to_decimal_test() {
  operators.apply_binary("add", int(1), dec(0.5))
  |> should.equal(Ok(dec(1.5)))
}

pub fn division_by_zero_is_empty_test() {
  operators.apply_binary("divide", int(1), int(0)) |> should.equal(Ok([]))
  operators.apply_binary("mod", int(1), int(0)) |> should.equal(Ok([]))
}

pub fn string_concat_test() {
  operators.apply_binary("add", str("a"), str("b"))
  |> should.equal(Ok(str("ab")))
}

pub fn empty_operand_propagates_test() {
  operators.apply_binary("add", [], int(1)) |> should.equal(Ok([]))
  operators.apply_binary("multiply", int(2), []) |> should.equal(Ok([]))
}

// --- comparison ---

pub fn comparison_test() {
  operators.apply_binary("greater_than", int(3), int(2))
  |> should.equal(Ok(bool(True)))
  operators.apply_binary("greater_or_equal", int(2), int(2))
  |> should.equal(Ok(bool(True)))
  operators.apply_binary("less_than", int(2), int(3))
  |> should.equal(Ok(bool(True)))
  operators.apply_binary("less_than", int(3), int(2))
  |> should.equal(Ok(bool(False)))
}

pub fn string_comparison_test() {
  operators.apply_binary("less_than", str("a"), str("b"))
  |> should.equal(Ok(bool(True)))
}

// --- equality ---

pub fn equality_test() {
  operators.apply_binary("equal", int(1), int(1))
  |> should.equal(Ok(bool(True)))
  // Integer and Decimal compare equal by value
  operators.apply_binary("equal", int(1), dec(1.0))
  |> should.equal(Ok(bool(True)))
  operators.apply_binary("not_equal", int(1), int(2))
  |> should.equal(Ok(bool(True)))
}

pub fn equality_with_empty_is_empty_test() {
  operators.apply_binary("equal", [], int(1)) |> should.equal(Ok([]))
}

// --- three-valued logic ---

pub fn logical_and_test() {
  operators.apply_binary("and", bool(True), bool(True))
  |> should.equal(Ok(bool(True)))
  operators.apply_binary("and", bool(True), bool(False))
  |> should.equal(Ok(bool(False)))
  // false and empty -> false
  operators.apply_binary("and", bool(False), [])
  |> should.equal(Ok(bool(False)))
  // true and empty -> empty
  operators.apply_binary("and", bool(True), []) |> should.equal(Ok([]))
}

pub fn logical_or_test() {
  operators.apply_binary("or", bool(False), bool(False))
  |> should.equal(Ok(bool(False)))
  // true or empty -> true
  operators.apply_binary("or", bool(True), []) |> should.equal(Ok(bool(True)))
  // false or empty -> empty
  operators.apply_binary("or", bool(False), []) |> should.equal(Ok([]))
}

pub fn logical_implies_test() {
  operators.apply_binary("implies", bool(False), bool(False))
  |> should.equal(Ok(bool(True)))
  operators.apply_binary("implies", bool(True), bool(False))
  |> should.equal(Ok(bool(False)))
}

// --- membership ---

pub fn membership_test() {
  let coll = [value.Integer(1), value.Integer(2), value.Integer(3)]
  operators.apply_binary("in", int(2), coll) |> should.equal(Ok(bool(True)))
  operators.apply_binary("in", int(9), coll) |> should.equal(Ok(bool(False)))
  operators.apply_binary("contains", coll, int(2))
  |> should.equal(Ok(bool(True)))
}

// --- union ---

pub fn union_test() {
  let a = [value.Integer(1), value.Integer(2)]
  let b = [value.Integer(2), value.Integer(3)]
  // merge, dedup, order of first appearance
  operators.apply_binary("union", a, b)
  |> should.equal(Ok([value.Integer(1), value.Integer(2), value.Integer(3)]))
}

pub fn union_dedups_within_and_across_test() {
  operators.apply_binary("union", int(1), int(1)) |> should.equal(Ok(int(1)))
  operators.apply_binary("union", [], int(5)) |> should.equal(Ok(int(5)))
}

// --- unary ---

pub fn unary_test() {
  operators.apply_unary("minus", int(5)) |> should.equal(Ok(int(-5)))
  operators.apply_unary("minus", dec(2.5)) |> should.equal(Ok(dec(-2.5)))
  operators.apply_unary("not", bool(True)) |> should.equal(Ok(bool(False)))
  operators.apply_unary("plus", int(5)) |> should.equal(Ok(int(5)))
  operators.apply_unary("minus", []) |> should.equal(Ok([]))
}
