///|
test "quality report counts cash-flow warnings and errors" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let flows = [
    @cashflow.CashFlow::new(date, 10.0, @cashflow.Interest, "a").unwrap(),
    @cashflow.CashFlow::new(date, 20.0, @cashflow.Principal, "b").unwrap(),
  ]
  let report = check_cash_flows(flows, reference)
  assert_eq(report.count(), 1)
  assert_eq(report.error_count(), 0)
}

///|
test "quality report detects an empty cash-flow stream" {
  let report = check_cash_flows([], @types.Date::new(2025, 1, 1).unwrap())
  assert_true(report.has_errors())
  assert_eq(report.error_count(), 1)
}

///|
test "quality report combines independent reports" {
  let report = combine_reports([
    CheckReport::new().add(CheckFinding::new("A", Info, "a")),
    CheckReport::new().add(CheckFinding::new("B", Warning, "b")),
  ])
  assert_eq(report.count(), 2)
}
