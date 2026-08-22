///|
test "parallel attribution reconciles base and shocked values" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let curve = @curve.DiscountCurve::flat(
    @curve.FlatCurve::new(reference, 0.04).unwrap(),
  )
  let flows = [
    @cashflow.CashFlow::new(date, 100.0, @cashflow.Principal, "maturity").unwrap(),
  ]
  let report = parallel_attribution(flows, curve, 0.0001).unwrap()
  assert_true(
    @types.Tolerance::new(0.000001).is_close(
      report.change,
      report.shocked - report.base,
    ),
  )
}
