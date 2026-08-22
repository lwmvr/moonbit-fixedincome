///|
test "projection aggregates same-date flows and discounts them" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let curve = @curve.DiscountCurve::flat(
    @curve.FlatCurve::new(reference, 0.05).unwrap(),
  )
  let projection = build_projection(
    [
      @cashflow.CashFlow::new(date, 60.0, @cashflow.Principal, "a").unwrap(),
      @cashflow.CashFlow::new(date, 40.0, @cashflow.Interest, "b").unwrap(),
    ],
    curve,
  ).unwrap()
  assert_eq(projection.points().length(), 1)
  assert_true(projection.cash_flow_total() == 100.0)
  assert_true(projection.present_value() < 100.0)
}

///|
test "projection rejects empty cash flows" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let curve = @curve.DiscountCurve::flat(
    @curve.FlatCurve::new(reference, 0.05).unwrap(),
  )
  match build_projection([], curve) {
    Ok(_) => fail("empty projection must fail")
    Err(_) => ()
  }
}
