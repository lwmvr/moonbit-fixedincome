///|
test "projection keeps dates in chronological order" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let first = @types.Date::new(2025, 7, 1).unwrap()
  let second = @types.Date::new(2026, 1, 1).unwrap()
  let curve = @curve.DiscountCurve::flat(
    @curve.FlatCurve::new(reference, 0.03).unwrap(),
  )
  let projection = build_projection(
    [
      @cashflow.CashFlow::new(second, 20.0, @cashflow.Principal, "second").unwrap(),
      @cashflow.CashFlow::new(first, 10.0, @cashflow.Principal, "first").unwrap(),
    ],
    curve,
  ).unwrap()
  assert_eq(projection.points()[0].date(), first)
  assert_eq(projection.points()[1].date(), second)
}

///|
test "projection point lookup returns none for an absent date" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let curve = @curve.DiscountCurve::flat(
    @curve.FlatCurve::new(reference, 0.03).unwrap(),
  )
  let projection = build_projection(
    [@cashflow.CashFlow::new(date, 20.0, @cashflow.Principal, "one").unwrap()],
    curve,
  ).unwrap()
  match projection.point_at(@types.Date::new(2027, 1, 1).unwrap()) {
    Some(_) => fail("date is absent")
    None => ()
  }
}
