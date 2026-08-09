///|
test "positive flat curve shock lowers fixed cash-flow value" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let maturity = @types.Date::new(2025, 1, 1).unwrap()
  let flows = [
    @cashflow.CashFlow::new(maturity, 1000.0, @cashflow.Principal, "maturity").unwrap(),
  ]
  let base = @curve.FlatCurve::new(reference, 0.04).unwrap()
  let result = stress_flat_curve(flows, base, 0.01).unwrap()
  assert_true(result.shocked_value < result.base_value)
}

///|
test "zero flat curve shock is identity" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let maturity = @types.Date::new(2025, 1, 1).unwrap()
  let flows = [
    @cashflow.CashFlow::new(maturity, 1000.0, @cashflow.Principal, "maturity").unwrap(),
  ]
  let base = @curve.FlatCurve::new(reference, 0.04).unwrap()
  let result = stress_flat_curve(flows, base, 0.0).unwrap()
  assert_true(
    @types.Tolerance::new(0.0000001).is_close(
      result.base_value,
      result.shocked_value,
    ),
  )
}

///|
fn assert_true(value : Bool) -> Unit raise Error {
  assert_eq(value, true)
}
