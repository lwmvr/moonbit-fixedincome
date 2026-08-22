///|
test "cash-flow metrics calculate kind counts and shares" {
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let flows = [
    @cashflow.CashFlow::new(date, 10.0, @cashflow.Interest, "i").unwrap(),
    @cashflow.CashFlow::new(date, 90.0, @cashflow.Principal, "p").unwrap(),
    @cashflow.CashFlow::new(date, -5.0, @cashflow.Fee, "f").unwrap(),
  ]
  assert_eq(count_kind(flows, @cashflow.Interest), 1)
  assert_true(sum_positive(flows) == 100.0)
  assert_true(principal_share(flows) > 0.9)
}

///|
test "cash-flow metrics calculate range variance and density" {
  let first = @types.Date::new(2026, 1, 1).unwrap()
  let second = @types.Date::new(2027, 1, 1).unwrap()
  let flows = [
    @cashflow.CashFlow::new(first, 10.0, @cashflow.Interest, "i").unwrap(),
    @cashflow.CashFlow::new(second, 20.0, @cashflow.Principal, "p").unwrap(),
  ]
  assert_true(amount_range(flows) == 10.0)
  assert_true(amount_variance(flows) > 20.0)
  assert_true(cash_flow_density(flows) > 0.0)
}
