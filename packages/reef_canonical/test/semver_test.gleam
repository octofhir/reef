import gleeunit/should
import reef_canonical/semver

pub fn parse_test() {
  let assert Ok(v) = semver.parse("4.0.1")
  v |> should.equal(semver.Version(4, 0, 1, ""))
  semver.parse("1.0.0-ballot")
  |> should.equal(Ok(semver.Version(1, 0, 0, "ballot")))
}

pub fn satisfies_caret_test() {
  let assert Ok(v) = semver.parse("1.4.2")
  semver.satisfies(v, "^1.2.0") |> should.be_true
  let assert Ok(v2) = semver.parse("2.0.0")
  semver.satisfies(v2, "^1.2.0") |> should.be_false
}

pub fn satisfies_tilde_and_comparators_test() {
  let assert Ok(v) = semver.parse("1.2.9")
  semver.satisfies(v, "~1.2.3") |> should.be_true
  let assert Ok(v2) = semver.parse("1.3.0")
  semver.satisfies(v2, "~1.2.3") |> should.be_false
  semver.satisfies(v, ">=1.0.0") |> should.be_true
  semver.satisfies(v, "<1.0.0") |> should.be_false
}

pub fn xrange_test() {
  let assert Ok(v) = semver.parse("1.2.5")
  semver.satisfies(v, "1.2.x") |> should.be_true
  semver.satisfies(v, "1.x") |> should.be_true
  semver.satisfies(v, "2.x") |> should.be_false
  semver.satisfies(v, "*") |> should.be_true
}

pub fn best_match_test() {
  let versions = ["1.0.0", "1.2.0", "1.4.3", "2.0.0", "1.4.10"]
  semver.best_match(versions, "^1.2.0") |> should.equal(Ok("1.4.10"))
  semver.best_match(versions, ">=2.0.0") |> should.equal(Ok("2.0.0"))
  semver.best_match(versions, "~1.2.0") |> should.equal(Ok("1.2.0"))
}
