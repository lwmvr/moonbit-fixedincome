///|
test "portfolio exposure separates positive and negative amounts" {
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let book = PortfolioBook::new([
    Holding::new("a", 2.0, [
      @cashflow.CashFlow::new(date, 100.0, @cashflow.Principal, "in").unwrap(),
      @cashflow.CashFlow::new(date, -10.0, @cashflow.Fee, "out").unwrap(),
    ]),
  ]).unwrap()
  let value = exposure(book)
  assert_eq(value.cash_flow_count, 2)
  assert_true(value.net_amount == 180.0)
  assert_true(portfolio_has_negative_exposure(book))
}

///|
test "portfolio exposure filters by kind and date" {
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let book = PortfolioBook::new([
    Holding::new("a", 1.0, [
      @cashflow.CashFlow::new(date, 50.0, @cashflow.Interest, "i").unwrap(),
    ]),
  ]).unwrap()
  assert_true(exposure_by_kind(book, @cashflow.Interest) == 50.0)
  assert_true(exposure_by_date(book, date) == 50.0)
}
