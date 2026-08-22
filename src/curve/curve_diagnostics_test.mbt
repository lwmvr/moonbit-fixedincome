///|
test "curve diagnostics reports monotonic factor span" {
  let curve = PiecewiseCurve::new(@types.Date::new(2025, 1, 1).unwrap(), [
    (@types.Date::new(2026, 1, 1).unwrap(), 0.95),
    (@types.Date::new(2027, 1, 1).unwrap(), 0.90),
  ]).unwrap()
  let report = diagnose_curve(curve)
  assert_true(report.monotone)
  assert_true(factor_span(curve) > 0.04)
}
