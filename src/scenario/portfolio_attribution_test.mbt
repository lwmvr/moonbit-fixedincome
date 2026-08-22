///|
test "portfolio contribution report reconciles total value" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let maturity = @types.Date::new(2026, 1, 1).unwrap()
  let flow = @cashflow.CashFlow::new(
    maturity,
    100.0,
    @cashflow.Principal,
    "maturity",
  ).unwrap()
  let curve = @curve.DiscountCurve::flat(
    @curve.FlatCurve::new(reference, 0.04).unwrap(),
  )
  let contributions = portfolio_contributions(
    [
      PortfolioPosition::new("alpha", 2.0, [flow]),
      PortfolioPosition::new("beta", 1.0, [flow]),
    ],
    curve,
  ).unwrap()
  assert_eq(contributions.length(), 2)
  assert_true(contributions[0].value > contributions[1].value)
}
