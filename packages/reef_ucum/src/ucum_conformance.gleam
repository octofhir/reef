//// UCUM conformance runner against the official UcumFunctionalTests.xml
//// (validation + conversion cases). Run:  gleam run -m ucum_conformance

import gleam/float
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import reef_ucum
import simplifile

pub fn main() {
  let assert Ok(xml) = simplifile.read("data/UcumFunctionalTests.xml")
  let lines = string.split(xml, "\n")
  let u = reef_ucum.new()

  let #(vpass, vfail) =
    list.fold(lines, #(0, 0), fn(acc, line) {
      case string.contains(line, "<case ") && string.contains(line, "valid=") {
        True -> {
          let unit = attr(line, "unit")
          let expect = attr(line, "valid") == "true"
          case reef_ucum.validate(u, unit) == expect {
            True -> #(acc.0 + 1, acc.1)
            False -> #(acc.0, acc.1 + 1)
          }
        }
        False -> acc
      }
    })

  let #(cpass, cfail) =
    list.fold(lines, #(0, 0), fn(acc, line) {
      case
        string.contains(line, "<case ") && string.contains(line, "srcUnit=")
      {
        True -> {
          let src = attr(line, "srcUnit")
          let dst = attr(line, "dstUnit")
          let value = parse_f(attr(line, "value"))
          let outcome = parse_f(attr(line, "outcome"))
          case reef_ucum.convert(u, value, src, dst) {
            Ok(got) ->
              case close(got, outcome) {
                True -> #(acc.0 + 1, acc.1)
                False -> #(acc.0, acc.1 + 1)
              }
            Error(_) -> #(acc.0, acc.1 + 1)
          }
        }
        False -> acc
      }
    })

  io.println(
    "validation: "
    <> int.to_string(vpass)
    <> "/"
    <> int.to_string(vpass + vfail)
    <> "   conversion: "
    <> int.to_string(cpass)
    <> "/"
    <> int.to_string(cpass + cfail),
  )
}

fn close(a: Float, b: Float) -> Bool {
  float.absolute_value(a -. b) <. 0.0001 *. { float.absolute_value(b) +. 1.0 }
}

fn parse_f(s: String) -> Float {
  case float.parse(s) {
    Ok(v) -> v
    Error(_) ->
      case int.parse(s) {
        Ok(v) -> int.to_float(v)
        Error(_) -> 0.0
      }
  }
}

fn attr(line: String, name: String) -> String {
  case string.split_once(line, name <> "=\"") {
    Error(_) -> ""
    Ok(#(_, after)) ->
      case string.split_once(after, "\"") {
        Ok(#(v, _)) -> v
        Error(_) -> ""
      }
  }
}
