///|
test "dv01 is positive for positive cash flows" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let curve = @curve.DiscountCurve::flat(
    @curve.FlatCurve::new(reference, 0.04).unwrap(),
  )
  let flows = [
    @cashflow.CashFlow::new(date, 100.0, @cashflow.Principal, "maturity").unwrap(),
  ]
  let result = dv01(flows, curve).unwrap()
  assert_true(result > 0.0)
}

///|
test "cash-flow matching reports residual by target date" {
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let source = [
    @cashflow.CashFlow::new(date, 100.0, @cashflow.Principal, "source").unwrap(),
  ]
  let target = [
    @cashflow.CashFlow::new(date, 95.0, @cashflow.Principal, "target").unwrap(),
  ]
  let result = match cash_flow_match(source, target) {
    Ok(value) => value
    Err(_) => fail("matching should succeed")
  }
  assert_true(result.residual > 4.9 && result.residual < 5.1)
}
