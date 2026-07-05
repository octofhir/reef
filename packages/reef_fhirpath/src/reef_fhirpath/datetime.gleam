//// Parsing of FHIRPath Date/DateTime/Time values into their components, for the
//// `yearOf`/`monthOf`/… family of functions. Values are ISO 8601 strings as
//// stored by the tokenizer (without the leading `@`).

import gleam/int
import gleam/option.{type Option, None, Some}
import gleam/string
import reef_fhirpath/value.{type FhirValue}

pub type Temporal {
  Temporal(
    year: Option(Int),
    month: Option(Int),
    day: Option(Int),
    hour: Option(Int),
    minute: Option(Int),
    second: Option(Int),
    millisecond: Option(Int),
    /// Timezone offset in minutes (Z = 0), if present.
    tz_minutes: Option(Int),
  )
}

/// Parse a Date/DateTime/Time value; other values are not temporal.
pub fn parse(v: FhirValue) -> Result(Temporal, Nil) {
  case v {
    value.Date(s) -> Ok(parse_string(s, False))
    value.DateTime(s) -> Ok(parse_string(s, False))
    value.Time(s) -> Ok(parse_string(s, True))
    _ -> Error(Nil)
  }
}

fn parse_string(s: String, is_time: Bool) -> Temporal {
  let #(date_part, time_part) = case is_time {
    True -> #("", s)
    False ->
      case string.split_once(s, "T") {
        Ok(#(d, t)) -> #(d, t)
        Error(_) -> #(s, "")
      }
  }

  let #(year, month, day) = parse_date(date_part)
  let #(time_core, tz) = split_tz(time_part)
  let #(hour, minute, second, milli) = parse_time(time_core)

  Temporal(year, month, day, hour, minute, second, milli, tz)
}

fn parse_date(part: String) -> #(Option(Int), Option(Int), Option(Int)) {
  case string.split(part, "-") {
    [y] -> #(to_int(y), None, None)
    [y, m] -> #(to_int(y), to_int(m), None)
    [y, m, d, ..] -> #(to_int(y), to_int(m), to_int(d))
    [] -> #(None, None, None)
  }
}

/// Split a timezone suffix (`Z`, `+05:00`, `-03:00`) off a time part.
fn split_tz(part: String) -> #(String, Option(Int)) {
  case part {
    "" -> #("", None)
    _ ->
      case string.split_once(part, "+") {
        Ok(#(core, tz)) -> #(core, Some(parse_offset(tz, 1)))
        Error(_) ->
          case string.ends_with(part, "Z") {
            True -> #(string.drop_end(part, 1), Some(0))
            False ->
              case string.split_once(part, "-") {
                Ok(#(core, tz)) -> #(core, Some(parse_offset(tz, -1)))
                Error(_) -> #(part, None)
              }
          }
      }
  }
}

fn parse_offset(tz: String, sign: Int) -> Int {
  case string.split(tz, ":") {
    [h, m, ..] -> sign * { unwrap0(to_int(h)) * 60 + unwrap0(to_int(m)) }
    [h] -> sign * unwrap0(to_int(h)) * 60
    [] -> 0
  }
}

fn parse_time(
  part: String,
) -> #(Option(Int), Option(Int), Option(Int), Option(Int)) {
  case part {
    "" -> #(None, None, None, None)
    _ ->
      case string.split(part, ":") {
        [h] -> #(to_int(h), None, None, None)
        [h, m] -> #(to_int(h), to_int(m), None, None)
        [h, m, sec_frac, ..] -> {
          let #(second, milli) = parse_seconds(sec_frac)
          #(to_int(h), to_int(m), second, milli)
        }
        [] -> #(None, None, None, None)
      }
  }
}

fn parse_seconds(sec_frac: String) -> #(Option(Int), Option(Int)) {
  case string.split_once(sec_frac, ".") {
    Ok(#(sec, frac)) -> #(to_int(sec), Some(frac_to_millis(frac)))
    Error(_) -> #(to_int(sec_frac), None)
  }
}

/// Fractional seconds -> milliseconds: right-pad/truncate to 3 digits
/// (".5" -> 500, ".12" -> 120, ".1239" -> 123).
fn frac_to_millis(frac: String) -> Int {
  let padded = string.slice(frac <> "000", 0, 3)
  unwrap0(to_int(padded))
}

fn to_int(s: String) -> Option(Int) {
  case int.parse(s) {
    Ok(n) -> Some(n)
    Error(_) -> None
  }
}

fn unwrap0(o: Option(Int)) -> Int {
  case o {
    Some(n) -> n
    None -> 0
  }
}
