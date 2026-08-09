///|
test "parallel curve sensitivity reports a positive dv01 for a bond" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let maturity = @types.Date::new(2025, 1, 1).unwrap()
  let flows = [
    @cashflow.CashFlow::new(maturity, 1000.0, @cashflow.Principal, "maturity").unwrap(),
  ]
  let curve = @curve.DiscountCurve::flat(
    @curve.FlatCurve::new(reference, 0.04).unwrap(),
  )
  let result = parallel_rate_sensitivity(flows, curve, 0.0001).unwrap()
  assert_true(result.shocked_value < result.base_value)
  assert_true(result.dv01 > 0.0)
  assert_true(result.relative_change < 0.0)
}

///|
test "parallel curve sensitivity rejects a non-positive shock" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let curve = @curve.DiscountCurve::flat(
    @curve.FlatCurve::new(reference, 0.04).unwrap(),
  )
  match parallel_rate_sensitivity([], curve, 0.0) {
    Err(error) => assert_eq(error, @types.InvalidSchedule)
    Ok(_) => fail("expected invalid shock")
  }
}
