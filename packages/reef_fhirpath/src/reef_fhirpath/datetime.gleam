//// Parsing of FHIRPath Date/DateTime/Time values into their components, for the
//// `yearOf`/`monthOf`/… family of functions. Values are ISO 8601 strings as
//// stored by the tokenizer (without the leading `@`).

import gleam/int
import gleam/option.{type Option, None, Some}
import gleam/order.{type Order}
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

type Duration {
  AddYears(Int)
  AddMonths(Int)
  AddMs(Int)
}

/// Add (or, for a negative amount, subtract) a quantity duration to a temporal
/// value, preserving its precision and timezone. Returns `Error` for units that
/// are not durations (e.g. `cm`, or the UCUM year/month `a`/`mo`, which the
/// spec only accepts as the calendar keywords `year`/`month`).
pub fn add_duration(
  v: FhirValue,
  amount: Float,
  unit: String,
) -> Result(FhirValue, Nil) {
  case parse(v), classify_unit(unit, truncate(amount)) {
    Ok(t), Ok(dur) -> Ok(rebuild(v, apply_duration(t, dur)))
    _, _ -> Error(Nil)
  }
}

fn classify_unit(unit: String, n: Int) -> Result(Duration, Nil) {
  case unit {
    "year" | "years" -> Ok(AddYears(n))
    "month" | "months" -> Ok(AddMonths(n))
    "week" | "weeks" | "wk" -> Ok(AddMs(n * 7 * 86_400_000))
    "day" | "days" | "d" -> Ok(AddMs(n * 86_400_000))
    "hour" | "hours" | "h" -> Ok(AddMs(n * 3_600_000))
    "minute" | "minutes" | "min" -> Ok(AddMs(n * 60_000))
    "second" | "seconds" | "s" -> Ok(AddMs(n * 1000))
    "millisecond" | "milliseconds" | "ms" -> Ok(AddMs(n))
    _ -> Error(Nil)
  }
}

fn apply_duration(t: Temporal, dur: Duration) -> Temporal {
  case dur {
    AddYears(n) -> Temporal(..t, year: Some(unwrap(t.year, 0) + n))
    AddMonths(n) -> {
      let total = { unwrap(t.year, 0) * 12 + unwrap(t.month, 1) - 1 } + n
      let year = floor_div(total, 12)
      let month = total - year * 12 + 1
      Temporal(..t, year: Some(year), month: Some(month))
    }
    AddMs(delta) ->
      case is_time_only(t) {
        True -> {
          let ms_of_day =
            mod(
              {
                unwrap(t.hour, 0)
                * 3600
                + unwrap(t.minute, 0)
                * 60
                + unwrap(t.second, 0)
              }
                * 1000
                + unwrap(t.millisecond, 0)
                + delta,
              86_400_000,
            )
          set_time(t, ms_of_day)
        }
        False ->
          case t.hour {
            // Date-only: a sub-day delta cannot change the date, so add whole days.
            None -> {
              let days =
                days_from_civil(
                  unwrap(t.year, 2000),
                  unwrap(t.month, 1),
                  unwrap(t.day, 1),
                )
                + floor_div(delta, 86_400_000)
              let #(y, m, d) = civil_from_days(days)
              Temporal(..t, year: Some(y), month: Some(m), day: Some(d))
            }
            Some(_) -> {
              let wall =
                to_ms(
                  unwrap(t.year, 2000),
                  unwrap(t.month, 1),
                  unwrap(t.day, 1),
                  unwrap(t.hour, 0),
                  unwrap(t.minute, 0),
                  unwrap(t.second, 0),
                  unwrap(t.millisecond, 0),
                  0,
                )
                + delta
              decompose(t, wall)
            }
          }
      }
  }
}

fn set_time(t: Temporal, ms_of_day: Int) -> Temporal {
  let hour = ms_of_day / 3_600_000
  let minute = { ms_of_day % 3_600_000 } / 60_000
  let second = { ms_of_day % 60_000 } / 1000
  let milli = ms_of_day % 1000
  Temporal(
    ..t,
    hour: Some(hour),
    minute: Some(minute),
    second: Some(second),
    millisecond: keep(t.millisecond, milli),
  )
}

fn decompose(t: Temporal, wall_ms: Int) -> Temporal {
  let days = floor_div(wall_ms, 86_400_000)
  let ms_of_day = wall_ms - days * 86_400_000
  let #(y, m, d) = civil_from_days(days)
  Temporal(
    ..t,
    year: Some(y),
    month: Some(m),
    day: Some(d),
    hour: Some(ms_of_day / 3_600_000),
    minute: Some({ ms_of_day % 3_600_000 } / 60_000),
    second: Some({ ms_of_day % 60_000 } / 1000),
    millisecond: keep(t.millisecond, ms_of_day % 1000),
  )
}

fn keep(original: Option(Int), computed: Int) -> Option(Int) {
  case original {
    Some(_) -> Some(computed)
    None -> None
  }
}

/// Rebuild an `@`-less literal string from a temporal at its original precision
/// (which components were present) and re-wrap in the same FhirValue kind.
fn rebuild(original: FhirValue, t: Temporal) -> FhirValue {
  let date = case t.year {
    None -> ""
    Some(y) ->
      pad4(y) <> opt_part("-", t.month, pad2) <> opt_part("-", t.day, pad2)
  }
  let time = case t.hour {
    None -> ""
    Some(h) ->
      "T"
      <> pad2(h)
      <> opt_part(":", t.minute, pad2)
      <> opt_part(":", t.second, pad2)
      <> opt_part(".", t.millisecond, pad3)
  }
  let tz = case t.tz_minutes {
    None -> ""
    Some(0) -> "Z"
    Some(mins) -> format_tz(mins)
  }
  let s = date <> time <> tz
  case original {
    value.Time(_) -> value.Time(s)
    value.DateTime(_) -> value.DateTime(s)
    _ -> value.Date(s)
  }
}

fn opt_part(sep: String, v: Option(Int), fmt: fn(Int) -> String) -> String {
  case v {
    Some(n) -> sep <> fmt(n)
    None -> ""
  }
}

fn format_tz(mins: Int) -> String {
  let sign = case mins < 0 {
    True -> "-"
    False -> "+"
  }
  let abs = int.absolute_value(mins)
  sign <> pad2(abs / 60) <> ":" <> pad2(abs % 60)
}

fn pad2(n: Int) -> String {
  string.pad_start(int.to_string(n), 2, "0")
}

fn pad3(n: Int) -> String {
  string.pad_start(int.to_string(n), 3, "0")
}

fn pad4(n: Int) -> String {
  string.pad_start(int.to_string(n), 4, "0")
}

fn truncate(f: Float) -> Int {
  case f <. 0.0 {
    True -> 0 - float_trunc(0.0 -. f)
    False -> float_trunc(f)
  }
}

@external(erlang, "erlang", "trunc")
fn float_trunc(f: Float) -> Int

fn floor_div(a: Int, b: Int) -> Int {
  case a % b != 0 && { a < 0 } != { b < 0 } {
    True -> a / b - 1
    False -> a / b
  }
}

fn mod(a: Int, b: Int) -> Int {
  let r = a % b
  case r < 0 {
    True -> r + b
    False -> r
  }
}

/// Inverse of `days_from_civil`.
fn civil_from_days(z: Int) -> #(Int, Int, Int) {
  let z = z + 719_468
  let era = case z >= 0 {
    True -> z / 146_097
    False -> { z - 146_096 } / 146_097
  }
  let doe = z - era * 146_097
  let yoe = { doe - doe / 1460 + doe / 36_524 - doe / 146_096 } / 365
  let y = yoe + era * 400
  let doy = doe - { 365 * yoe + yoe / 4 - yoe / 100 }
  let mp = { 5 * doy + 2 } / 153
  let d = doy - { 153 * mp + 2 } / 5 + 1
  let m = case mp < 10 {
    True -> mp + 3
    False -> mp - 9
  }
  let y = case m <= 2 {
    True -> y + 1
    False -> y
  }
  #(y, m, d)
}

/// Compare two temporal values with FHIRPath precision semantics. Returns
/// `Error` if either is not temporal or the two are different kinds
/// (date vs time). `Ok(None)` means the result is indeterminate (the values
/// overlap because one is less precise) and the operator should yield empty.
pub fn compare(a: FhirValue, b: FhirValue) -> Result(Option(Order), Nil) {
  case parse(a), parse(b) {
    Ok(ta), Ok(tb) ->
      case is_time_only(ta) == is_time_only(tb) {
        True -> Ok(compare_temporal(ta, tb))
        False -> Error(Nil)
      }
    _, _ -> Error(Nil)
  }
}

fn is_time_only(t: Temporal) -> Bool {
  t.year == None && t.hour != None
}

fn compare_temporal(a: Temporal, b: Temporal) -> Option(Order) {
  let #(a_lo, a_hi, a_point) = range_ms(a)
  let #(b_lo, b_hi, b_point) = range_ms(b)
  case a_point && b_point {
    True -> Some(int.compare(a_lo, b_lo))
    False ->
      case a_lo == b_lo && a_hi == b_hi {
        // Same precision, same instant range — definitely equal.
        True -> Some(order.Eq)
        False ->
          case a_hi < b_lo, b_hi < a_lo {
            True, _ -> Some(order.Lt)
            _, True -> Some(order.Gt)
            // Overlapping ranges of differing precision — indeterminate.
            _, _ -> None
          }
      }
  }
}

/// The instant range [lo, hi] in milliseconds (UTC) a temporal covers, plus
/// whether it is a single point (second-or-finer precision).
fn range_ms(t: Temporal) -> #(Int, Int, Bool) {
  // Fill absent date parts with a common constant so time-only values compare;
  // absent time parts fill to the low end of the range.
  let year = unwrap(t.year, 2000)
  let month = unwrap(t.month, 1)
  let day = unwrap(t.day, 1)
  let hour = unwrap(t.hour, 0)
  let minute = unwrap(t.minute, 0)
  let second = unwrap(t.second, 0)
  let milli = unwrap(t.millisecond, 0)
  let tz = unwrap(t.tz_minutes, 0)

  let lo = to_ms(year, month, day, hour, minute, second, milli, tz)

  // A specified seconds field (fractional included) is a point; coarser fields
  // span the remainder of that field.
  case t.second {
    Some(_) -> #(lo, lo, True)
    None ->
      case t.minute {
        Some(_) -> #(lo, lo + 59_999, False)
        None ->
          case t.hour {
            Some(_) -> #(lo, lo + 3_599_999, False)
            None ->
              case t.day {
                Some(_) -> #(lo, lo + 86_399_999, False)
                None ->
                  case t.month {
                    Some(_) -> #(
                      lo,
                      lo + days_in_month(year, month) * 86_400_000 - 1,
                      False,
                    )
                    None -> #(lo, lo + year_days(year) * 86_400_000 - 1, False)
                  }
              }
          }
      }
  }
}

fn to_ms(
  year: Int,
  month: Int,
  day: Int,
  hour: Int,
  minute: Int,
  second: Int,
  milli: Int,
  tz_minutes: Int,
) -> Int {
  let days = days_from_civil(year, month, day)
  days
  * 86_400_000
  + hour
  * 3_600_000
  + minute
  * 60_000
  + second
  * 1000
  + milli
  - tz_minutes
  * 60_000
}

/// Days since 1970-01-01 (proleptic Gregorian). Howard Hinnant's algorithm.
fn days_from_civil(y: Int, m: Int, d: Int) -> Int {
  let y = case m <= 2 {
    True -> y - 1
    False -> y
  }
  let era = case y >= 0 {
    True -> y / 400
    False -> { y - 399 } / 400
  }
  let yoe = y - era * 400
  let mp = case m > 2 {
    True -> m - 3
    False -> m + 9
  }
  let doy = { 153 * mp + 2 } / 5 + d - 1
  let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
  era * 146_097 + doe - 719_468
}

fn is_leap(year: Int) -> Bool {
  { year % 4 == 0 && year % 100 != 0 } || year % 400 == 0
}

fn year_days(year: Int) -> Int {
  case is_leap(year) {
    True -> 366
    False -> 365
  }
}

fn days_in_month(year: Int, month: Int) -> Int {
  case month {
    1 | 3 | 5 | 7 | 8 | 10 | 12 -> 31
    4 | 6 | 9 | 11 -> 30
    2 ->
      case is_leap(year) {
        True -> 29
        False -> 28
      }
    _ -> 30
  }
}

fn unwrap(o: Option(Int), default: Int) -> Int {
  case o {
    Some(n) -> n
    None -> default
  }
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
