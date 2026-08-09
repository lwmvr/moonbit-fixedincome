///|
test "present value discounts every cash flow" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let maturity = @types.Date::new(2024, 12, 31).unwrap()
  let flows = [
    @cashflow.CashFlow::new(maturity, 1000.0, @cashflow.Principal, "maturity").unwrap(),
  ]
  let curve = @curve.FlatCurve::new(reference, 0.05).unwrap()
  let value = present_value(flows, @curve.DiscountCurve::flat(curve)).unwrap()
  assert_true(value.value < 953.0 && value.value > 951.0)
}

///|
test "yield solver recovers simple one-year yield" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let maturity = @types.Date::new(2024, 12, 31).unwrap()
  let flows = [
    @cashflow.CashFlow::new(maturity, 1050.0, @cashflow.Principal, "maturity").unwrap(),
  ]
  let result = yield_to_maturity(flows, 1000.0, reference, 0.0, 0.2).unwrap()
  assert_true(@types.Tolerance::new(0.0001).is_close(result.yield_rate, 0.05))
  assert_true(result.converged)
}

///|
fn assert_true(value : Bool) -> Unit raise Error {
  assert_eq(value, true)
}
