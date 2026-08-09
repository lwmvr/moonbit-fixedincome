///|
test "flat curve discounts a one-year cash flow" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let maturity = @types.Date::new(2024, 12, 31).unwrap()
  let curve = FlatCurve::new(reference, 0.05).unwrap()
  let factor = curve.discount_factor(maturity).unwrap()
  assert_true(@types.Tolerance::new(0.0001).is_close(factor, 1.0 / 1.05))
}

///|
test "piecewise curve interpolates discount factors" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let mid = @types.Date::new(2024, 7, 2).unwrap()
  let end = @types.Date::new(2025, 1, 1).unwrap()
  let curve = PiecewiseCurve::new(reference, [(reference, 1.0), (end, 0.9)]).unwrap()
  let factor = curve.discount_factor(mid).unwrap()
  assert_true(factor < 0.96 && factor > 0.94)
}

///|
fn assert_true(value : Bool) -> Unit raise Error {
  assert_eq(value, true)
}
