///|
test "cash-flow statistics calculate weighted life and kind totals" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let first = @types.Date::new(2026, 1, 1).unwrap()
  let second = @types.Date::new(2027, 1, 1).unwrap()
  let stats = cash_flow_statistics(
    [
      CashFlow::new(first, 10.0, Interest, "interest").unwrap(),
      CashFlow::new(second, 100.0, Principal, "principal").unwrap(),
    ],
    reference,
  ).unwrap()
  assert_eq(stats.count, 2)
  assert_true(stats.principal_total == 100.0)
  assert_true(stats.weighted_years > 1.8 && stats.weighted_years < 2.0)
}

///|
test "merge cash flows sorts and combines same-date kinds" {
  let first = @types.Date::new(2026, 1, 1).unwrap()
  let second = @types.Date::new(2027, 1, 1).unwrap()
  let merged = merge_cash_flows([
    CashFlow::new(second, 3.0, Interest, "b").unwrap(),
    CashFlow::new(first, 2.0, Interest, "a").unwrap(),
    CashFlow::new(first, 4.0, Interest, "c").unwrap(),
  ]).unwrap()
  assert_eq(merged.length(), 2)
  assert_true(merged[0].amount == 6.0)
}

///|
test "scaling preserves cash-flow metadata" {
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let scaled = scale_cash_flows(
    [CashFlow::new(date, 10.0, Fee, "fee").unwrap()],
    2.0,
  ).unwrap()
  assert_eq(scaled[0].label, "fee")
  assert_true(scaled[0].amount == 20.0)
}
