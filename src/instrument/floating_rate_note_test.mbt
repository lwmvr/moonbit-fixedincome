///|
test "floating note projects one reset rate per coupon period" {
  let note = FloatingRateNote::new(
    @types.Date::new(2025, 1, 1).unwrap(),
    @types.Date::new(2026, 1, 1).unwrap(),
    1000.0,
    0.005,
    @calendar.Quarterly,
    @calendar.Actual365Fixed,
    @calendar.HolidayCalendar::empty(),
    @calendar.Unadjusted,
  ).unwrap()
  let rule = @cashflow.FloatingRateRule::new(0.0, 0.0, Some(0.04)).unwrap()
  let flows = note.cash_flows_with_rule(rule, [0.02, 0.03, 0.05, 0.01]).unwrap()
  assert_eq(flows.length(), 5)
  assert_true(flows[0].amount > 4.0)
  assert_true(flows[2].amount < 14.0)
}
