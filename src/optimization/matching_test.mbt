///|
test "cash-flow matching computes coverage and residual" {
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let target = MatchingTarget::new(date, 80.0).unwrap()
  let allocations = match_cash_flows(
    [
      @cashflow.CashFlow::new(date, 100.0, @cashflow.Principal, "source").unwrap(),
    ],
    [target],
  ).unwrap()
  assert_true(matching_coverage(allocations) == 1.0)
  assert_true(matching_is_complete(allocations))
}

///|
test "cash-flow matching exposes uncovered targets" {
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let allocations = match_cash_flows([], [
    MatchingTarget::new(date, 80.0).unwrap(),
  ]).unwrap()
  assert_true(matching_residual(allocations) == 80.0)
  assert_true(!matching_is_complete(allocations))
}
