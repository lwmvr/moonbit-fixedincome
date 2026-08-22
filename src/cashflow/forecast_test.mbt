///|
test "cash-flow forecast tracks inflow and outflow" {
  let first = @types.Date::new(2026, 1, 1).unwrap()
  let second = @types.Date::new(2027, 1, 1).unwrap()
  let points = forecast_points(100.0, [
    CashFlow::new(first, 25.0, Principal, "in").unwrap(),
    CashFlow::new(second, -10.0, Fee, "out").unwrap(),
  ]).unwrap()
  assert_true(forecast_total_inflow(points) == 25.0)
  assert_true(forecast_total_outflow(points) == 10.0)
  assert_true(forecast_peak_balance(points) == 125.0)
}

///|
test "empty forecast has no negative balance" {
  let points = forecast_points(0.0, []).unwrap()
  assert_eq(forecast_negative_count(points), 0)
}
