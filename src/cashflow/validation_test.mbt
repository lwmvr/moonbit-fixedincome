///|
test "cash-flow validation rejects a date that moves backwards" {
  let first = @types.Date::new(2025, 6, 30).unwrap()
  let second = @types.Date::new(2025, 1, 1).unwrap()
  let flows = [
    CashFlow::new(first, 10.0, Interest, "late").unwrap(),
    CashFlow::new(second, 100.0, Principal, "early").unwrap(),
  ]
  match CashFlowBook::new(flows) {
    Ok(_) => fail("backwards cash flows must be rejected")
    Err(_) => ()
  }
}

///|
test "cash-flow book reports totals by kind" {
  let date = @types.Date::new(2025, 6, 30).unwrap()
  let flows = [
    CashFlow::new(date, 10.0, Interest, "coupon").unwrap(),
    CashFlow::new(date, 100.0, Principal, "principal").unwrap(),
  ]
  let book = CashFlowBook::new(flows).unwrap()
  assert_true(@types.Tolerance::new(0.000001).is_close(
    book.total_by_kind(Interest),
    10.0,
  ))
  assert_eq(book.len(), 2)
}
