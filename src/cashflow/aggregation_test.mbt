///|
test "cash-flow summary separates instrument components" {
  let date = @types.Date::new(2025, 1, 1).unwrap()
  let flows = [
    CashFlow::new(date, 12.0, Interest, "coupon").unwrap(),
    CashFlow::new(date, 100.0, Principal, "principal").unwrap(),
    CashFlow::new(date, 4.0, Fee, "fee").unwrap(),
    CashFlow::new(date, 8.0, Prepayment, "prepayment").unwrap(),
  ]
  let summary = summarize(flows)
  assert_eq(summary.count, 4)
  assert_eq(summary.interest, 12.0)
  assert_eq(summary.principal, 100.0)
  assert_eq(summary.fee, 4.0)
  assert_eq(summary.prepayment, 8.0)
  assert_eq(summary.total, 124.0)
}

///|
test "cash-flow summary handles an empty stream" {
  let summary = summarize([])
  assert_eq(summary.count, 0)
  assert_eq(summary.total, 0.0)
}
