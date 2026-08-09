///|
test "portfolio valuation aggregates weighted positions" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let maturity = @types.Date::new(2025, 1, 1).unwrap()
  let flow = @cashflow.CashFlow::new(
    maturity,
    100.0,
    @cashflow.Principal,
    "maturity",
  ).unwrap()
  let curve = @curve.DiscountCurve::flat(
    @curve.FlatCurve::new(reference, 0.04).unwrap(),
  )
  let result = portfolio_present_value(
    [
      { label: "alpha", quantity: 2.0, cash_flows: [flow] },
      { label: "beta", quantity: 3.0, cash_flows: [flow] },
    ],
    curve,
  ).unwrap()
  assert_eq(result.position_count, 2)
  assert_true(result.value > 480.0 && result.value < 490.0)
}

///|
test "portfolio valuation rejects non-positive quantity" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let curve = @curve.DiscountCurve::flat(
    @curve.FlatCurve::new(reference, 0.04).unwrap(),
  )
  match
    portfolio_present_value(
      [{ label: "invalid", quantity: 0.0, cash_flows: [] }],
      curve,
    ) {
    Err(error) => assert_eq(error, @types.InvalidMoney)
    Ok(_) => fail("expected invalid quantity")
  }
}
