///|
test "fixed rate bond generates coupon and principal cash flows" {
  let bond = FixedRateBond::new(
    @types.Date::new(2024, 1, 1).unwrap(),
    @types.Date::new(2025, 1, 1).unwrap(),
    1000.0,
    0.04,
    @calendar.SemiAnnual,
    @calendar.Actual365Fixed,
    @calendar.HolidayCalendar::empty(),
    @calendar.Unadjusted,
  ).unwrap()
  let flows = bond.cash_flows().unwrap()
  assert_eq(flows.length(), 3)
  assert_eq(flows[2].kind, @cashflow.Principal)
}

///|
test "zero coupon note has one principal payment" {
  let note = ZeroCouponNote::new(
    @types.Date::new(2024, 1, 1).unwrap(),
    @types.Date::new(2025, 1, 1).unwrap(),
    1000.0,
  ).unwrap()
  let flows = note.cash_flows().unwrap()
  assert_eq(flows.length(), 1)
  assert_eq(flows[0].kind, @cashflow.Principal)
}

///|
test "amortizing loan delegates to equal principal schedule" {
  let loan = AmortizingLoan::new(
    @types.Date::new(2024, 1, 1).unwrap(),
    @types.Date::new(2025, 1, 1).unwrap(),
    1200.0,
    0.08,
    @calendar.Quarterly,
    @calendar.Actual365Fixed,
    @calendar.HolidayCalendar::empty(),
    @calendar.Unadjusted,
  ).unwrap()
  let payments = loan.equal_principal_payments([]).unwrap()
  assert_eq(payments.length(), 4)
  assert_eq(payments[3].balance, 0.0)
}
