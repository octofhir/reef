# Task 12: Date/Time Functions Implementation

## 🎯 Objective
Implement date, time, and temporal functions for FHIRPath expressions.

## 📋 Requirements

### 1. Current Date/Time Functions
```gleam
pub fn now_func(context: EvaluationContext) -> EvaluatorResult
pub fn today_func(context: EvaluationContext) -> EvaluatorResult  
pub fn timezone_offset_of_func(datetime: Collection, context: EvaluationContext) -> EvaluatorResult
```

### 2. Date/Time Component Functions
```gleam
pub fn year_of_func(date: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn month_of_func(date: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn day_of_func(date: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn hour_of_func(datetime: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn minute_of_func(datetime: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn second_of_func(datetime: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn millisecond_of_func(datetime: Collection, context: EvaluationContext) -> EvaluatorResult
```

### 3. Date/Time Conversion Functions
```gleam
pub fn to_date_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn to_datetime_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn to_time_func(value: Collection, context: EvaluationContext) -> EvaluatorResult
```

### 4. Date/Time Arithmetic  
```gleam
pub fn add_duration_func(datetime: Collection, duration: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn subtract_duration_func(datetime: Collection, duration: Collection, context: EvaluationContext) -> EvaluatorResult
pub fn date_difference_func(date1: Collection, date2: Collection, precision: Collection, context: EvaluationContext) -> EvaluatorResult
```

## 🧪 Testing Requirements

### Current Time Tests
```gleam
// now() function should return current datetime
let now_result = now_func(ctx)
assert result.is_ok(now_result)
// Verify it's a valid datetime format

// today() function should return current date
let today_result = today_func(ctx)
assert result.is_ok(today_result)
// Verify it's a valid date format without time
```

### Component Extraction Tests
```gleam
// Date component extraction
let date = [DateTime("2023-07-15T14:30:25.123Z")]
assert year_of_func(date, ctx) == Ok([Integer(2023)])
assert month_of_func(date, ctx) == Ok([Integer(7)])
assert day_of_func(date, ctx) == Ok([Integer(15)])
assert hour_of_func(date, ctx) == Ok([Integer(14)])
assert minute_of_func(date, ctx) == Ok([Integer(30)])
assert second_of_func(date, ctx) == Ok([Integer(25)])
assert millisecond_of_func(date, ctx) == Ok([Integer(123)])
```

### Conversion Tests
```gleam
// String to date conversion
assert to_date_func([String("2023-07-15")], ctx) == Ok([Date("2023-07-15")])

// Date to datetime conversion  
assert to_datetime_func([Date("2023-07-15")], ctx) == Ok([DateTime("2023-07-15T00:00:00")])

// Invalid format should error
assert to_date_func([String("invalid-date")], ctx) |> result.is_error()
```

### Edge Cases
```gleam
// Empty collections
assert year_of_func([], ctx) == Ok([])

// Invalid datetime formats
assert year_of_func([String("not-a-date")], ctx) |> result.is_error()

// Timezone handling
let utc_time = [DateTime("2023-07-15T14:30:25Z")]
let local_time = [DateTime("2023-07-15T14:30:25-05:00")]
assert timezone_offset_of_func(local_time, ctx) == Ok([Integer(-300)]) // -5 hours in minutes
```

## 📁 Files to Create
- `src/functions/datetime.gleam` - Date/time function implementations
- `src/datetime_utils.gleam` - Date/time parsing and utilities
- `test/functions/datetime_test.gleam` - Date/time function tests

## 🔗 Dependencies
- Date/time parsing library for ISO 8601 formats
- Timezone handling utilities
- Duration parsing for arithmetic operations

## ✅ Success Criteria
- [ ] All date/time functions implemented correctly
- [ ] ISO 8601 format support
- [ ] Timezone handling and conversion
- [ ] Date/time arithmetic operations
- [ ] Proper error handling for invalid formats
- [ ] Edge case handling (leap years, DST, etc.)

## 📊 Validation
Test against JSON test cases:
- `test-cases/now.json`
- `test-cases/today.json`
- `test-cases/year-of.json`
- `test-cases/month-of.json`
- `test-cases/day-of.json`
- `test-cases/hour-of.json`
- `test-cases/to-date.json`
- `test-cases/timezone-offset-of.json`