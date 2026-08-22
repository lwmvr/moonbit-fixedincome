///|
test "validation suite detects unordered dates" {
  let report = check_date_order([
    @types.Date::new(2025, 1, 2).unwrap(),
    @types.Date::new(2025, 1, 1).unwrap(),
  ])
  assert_true(report.has_errors())
}

///|
test "validation suite allows negative cash amounts but warns" {
  let report = check_amounts([-1.0, 2.0])
  assert_eq(report.error_count(), 0)
  assert_eq(report.count(), 1)
}

///|
test "validation suite detects invalid rates and factors" {
  let report = run_basic_suite([], [], [-1.1], [1.01, 0.9])
  assert_true(report.error_count() >= 2)
}

///|
test "probability validation requires a complete distribution" {
  assert_true(check_probability_sum([0.2, 0.8]).error_count() == 0)
  assert_true(check_probability_sum([0.2, 0.2]).has_errors())
}
