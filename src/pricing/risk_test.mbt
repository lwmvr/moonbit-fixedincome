///|
test "risk metrics report duration and convexity for a coupon flow" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let first = @types.Date::new(2024, 7, 1).unwrap()
  let maturity = @types.Date::new(2025, 1, 1).unwrap()
  let flows = [
    @cashflow.CashFlow::new(first, 20.0, @cashflow.Interest, "coupon").unwrap(),
    @cashflow.CashFlow::new(maturity, 1020.0, @cashflow.Principal, "maturity").unwrap(),
  ]
  let metrics = risk_metrics(flows, reference, 0.04).unwrap()
  assert_true(metrics.macaulay_duration > 0.9)
  assert_true(metrics.modified_duration < metrics.macaulay_duration)
  assert_true(metrics.convexity > 0.0)
}

///|
test "clean price subtracts accrued interest from dirty price" {
  assert_eq(clean_price(101.5, 1.5), 100.0)
}
