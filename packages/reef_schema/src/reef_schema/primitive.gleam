//// FHIR primitive value validation — the format/range checks the Rust
//// octofhir/fhirschema validator runs after the JSON-type check: FHIR regexes
//// for code/id/oid/uuid/base64/date/dateTime/instant/time, 32-bit integer
//// ranges for integer/unsignedInt/positiveInt, and non-empty string/uri.
//// Returns an error message (matching the Rust wording) or `Ok`.

import gleam/int
import gleam/string
import reef_fhirpath/value.{type FhirValue}

// FHIR primitive regexes (verbatim from octofhir/fhirschema).
const re_date = "^([0-9]([0-9]([0-9][1-9]|[1-9]0)|[1-9]00)|[1-9]000)(-(0[1-9]|1[0-2])(-(0[1-9]|[1-2][0-9]|3[0-1]))?)?$"

const re_datetime = "^([0-9]([0-9]([0-9][1-9]|[1-9]0)|[1-9]00)|[1-9]000)(-(0[1-9]|1[0-2])(-(0[1-9]|[1-2][0-9]|3[0-1])(T([01][0-9]|2[0-3]):[0-5][0-9]:([0-5][0-9]|60)(\\.[0-9]{1,9})?(Z|[+\\-]((0[0-9]|1[0-3]):[0-5][0-9]|14:00)))?)?)?$"

const re_instant = "^([0-9]([0-9]([0-9][1-9]|[1-9]0)|[1-9]00)|[1-9]000)-(0[1-9]|1[0-2])-(0[1-9]|[1-2][0-9]|3[0-1])T([01][0-9]|2[0-3]):[0-5][0-9]:([0-5][0-9]|60)(\\.[0-9]{1,9})?(Z|[+\\-]((0[0-9]|1[0-3]):[0-5][0-9]|14:00))$"

const re_time = "^([01][0-9]|2[0-3]):[0-5][0-9]:([0-5][0-9]|60)(\\.[0-9]{1,9})?$"

const re_code = "^[^\\s]+(\\s[^\\s]+)*$"

const re_id = "^[A-Za-z0-9\\-\\.]{1,64}$"

const re_oid = "^urn:oid:[0-2](\\.(0|[1-9][0-9]*))+$"

const re_uuid = "^urn:uuid:[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$"

const re_base64 = "^(\\s*[0-9a-zA-Z+/=]\\s*){4,}$"

const int32_min = -2_147_483_648

const int32_max = 2_147_483_647

/// Validate a value against a FHIR primitive type code. Assumes the JSON-level
/// type already matched; checks format/range. `Ok(Nil)` means valid.
pub fn check(v: FhirValue, code: String) -> Result(Nil, String) {
  case code {
    "boolean" | "decimal" | "integer64" -> Ok(Nil)

    "integer" ->
      int_range(v, int32_min, int32_max, "integer out of 32-bit range")
    "unsignedInt" ->
      int_range(v, 0, int32_max, "unsignedInt out of range [0, 2^31-1]")
    "positiveInt" ->
      int_range(v, 1, int32_max, "positiveInt out of range [1, 2^31-1]")

    "string" | "markdown" | "xhtml" -> non_empty(v, code)
    "uri" | "url" | "canonical" -> non_empty(v, code)

    "code" -> regex(v, re_code, "code does not match FHIR regex")
    "id" -> regex(v, re_id, "id does not match FHIR regex")
    "oid" -> regex(v, re_oid, "oid does not match FHIR regex")
    "uuid" -> regex(v, re_uuid, "uuid does not match FHIR regex")
    "base64Binary" ->
      regex(v, re_base64, "base64Binary does not match FHIR regex")

    "date" ->
      case regex(v, re_date, "date does not match FHIR regex") {
        Error(e) -> Error(e)
        Ok(_) -> calendar(v, "date is not a valid calendar date")
      }
    "dateTime" ->
      case regex(v, re_datetime, "dateTime does not match FHIR regex") {
        Error(e) -> Error(e)
        Ok(_) -> calendar(v, "dateTime is not a valid calendar date")
      }
    "instant" ->
      case regex(v, re_instant, "instant does not match FHIR regex") {
        Error(e) -> Error(e)
        Ok(_) -> calendar(v, "instant is not a valid calendar date")
      }
    "time" -> regex(v, re_time, "time does not match FHIR regex")

    // Not a format-checked primitive.
    _ -> Ok(Nil)
  }
}

fn text(v: FhirValue) -> String {
  case v {
    value.String(s) -> s
    value.Date(s) | value.DateTime(s) | value.Time(s) -> s
    _ -> ""
  }
}

fn non_empty(v: FhirValue, code: String) -> Result(Nil, String) {
  case text(v) {
    "" -> Error(code <> " must not be empty")
    _ -> Ok(Nil)
  }
}

fn regex(v: FhirValue, pattern: String, msg: String) -> Result(Nil, String) {
  let s = text(v)
  case regex_match(pattern, s) {
    True -> Ok(Nil)
    False -> Error(msg <> ": \"" <> s <> "\"")
  }
}

fn int_range(
  v: FhirValue,
  lo: Int,
  hi: Int,
  msg: String,
) -> Result(Nil, String) {
  case v {
    value.Integer(n) if n >= lo && n <= hi -> Ok(Nil)
    value.Integer(n) -> Error(msg <> ": " <> int.to_string(n))
    _ -> Ok(Nil)
  }
}

/// Calendar validity for the date portion (YYYY-MM-DD) — rejects e.g.
/// 2024-02-31, 2023-02-29. Partial dates (YYYY, YYYY-MM) pass.
fn calendar(v: FhirValue, msg: String) -> Result(Nil, String) {
  let s = text(v)
  case valid_calendar_date(s) {
    True -> Ok(Nil)
    False -> Error(msg <> ": \"" <> s <> "\"")
  }
}

fn valid_calendar_date(s: String) -> Bool {
  case string.length(s) >= 10 {
    False -> True
    True -> {
      let date = string.slice(s, 0, 10)
      case parse_ymd(date) {
        Ok(#(y, m, d)) -> valid_ymd(y, m, d)
        Error(_) -> False
      }
    }
  }
}

fn parse_ymd(date: String) -> Result(#(Int, Int, Int), Nil) {
  case string.split(date, "-") {
    [ys, ms, ds] ->
      case int.parse(ys), int.parse(ms), int.parse(ds) {
        Ok(y), Ok(m), Ok(d) -> Ok(#(y, m, d))
        _, _, _ -> Error(Nil)
      }
    _ -> Error(Nil)
  }
}

fn valid_ymd(y: Int, m: Int, d: Int) -> Bool {
  case m >= 1 && m <= 12 && d >= 1 {
    False -> False
    True -> d <= days_in_month(y, m)
  }
}

fn days_in_month(y: Int, m: Int) -> Int {
  case m {
    1 | 3 | 5 | 7 | 8 | 10 | 12 -> 31
    4 | 6 | 9 | 11 -> 30
    2 ->
      case is_leap(y) {
        True -> 29
        False -> 28
      }
    _ -> 0
  }
}

fn is_leap(y: Int) -> Bool {
  { y % 4 == 0 && y % 100 != 0 } || y % 400 == 0
}

@external(erlang, "reef_schema_ffi", "regex_match")
fn regex_match(pattern: String, subject: String) -> Bool
