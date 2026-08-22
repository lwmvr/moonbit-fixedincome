///|
test "portfolio book aggregates quantities and cash flows" {
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let flow = @cashflow.CashFlow::new(
    date,
    100.0,
    @cashflow.Principal,
    "maturity",
  ).unwrap()
  let book = PortfolioBook::new([
    Holding::new("a", 2.0, [flow]),
    Holding::new("b", 1.0, [flow]),
  ]).unwrap()
  assert_eq(book.count(), 2)
  assert_true(book.total_quantity() == 3.0)
  assert_true(book.aggregate_cash_flows().unwrap()[0].amount == 300.0)
}

///|
test "portfolio book rejects duplicate labels" {
  match
    PortfolioBook::new([Holding::new("a", 1.0, []), Holding::new("a", 2.0, [])]) {
    Ok(_) => fail("duplicate labels must fail")
    Err(_) => ()
  }
}

///|
test "portfolio weights sum to one" {
  let book = PortfolioBook::new([
    Holding::new("a", 1.0, []),
    Holding::new("b", 3.0, []),
  ]).unwrap()
  let weights = book.weights()
  assert_true(
    @types.Tolerance::new(0.000001).is_close(weights[0] + weights[1], 1.0),
  )
}
