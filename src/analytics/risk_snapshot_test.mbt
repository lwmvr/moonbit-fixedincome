///|
test "risk snapshot exposes market value and key-rate count" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let curve = @curve.DiscountCurve::flat(
    @curve.FlatCurve::new(reference, 0.04).unwrap(),
  )
  let flows = [
    @cashflow.CashFlow::new(date, 100.0, @cashflow.Principal, "maturity").unwrap(),
  ]
  let snapshot = risk_snapshot(flows, reference, 0.04, curve, [0.04, 0.05]).unwrap()
  assert_true(snapshot.market_value() > 95.0)
  assert_eq(snapshot.key_rate_count(), 2)
}
