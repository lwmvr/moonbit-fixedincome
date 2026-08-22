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
test "piecewise curve interpolates from the reference date before first node" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let middle = @types.Date::new(2025, 4, 1).unwrap()
  let curve = PiecewiseCurve::new(reference, [
    (@types.Date::new(2025, 7, 1).unwrap(), 0.98),
    (@types.Date::new(2026, 1, 1).unwrap(), 0.95),
  ]).unwrap()
  let factor = curve.discount_factor(middle).unwrap()
  assert_true(factor < 1.0 && factor > 0.97)
}

///|
fn assert_true(value : Bool) -> Unit raise Error {
  assert_eq(value, true)
}
