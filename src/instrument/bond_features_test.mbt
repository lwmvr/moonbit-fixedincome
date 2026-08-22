///|
test "fixed bond exposes coupon, notional, and cash-flow count" {
  let bond = FixedRateBond::new(
    @types.Date::new(2025, 1, 1).unwrap(),
    @types.Date::new(2026, 1, 1).unwrap(),
    1000.0,
    0.04,
    @calendar.SemiAnnual,
    @calendar.Actual365Fixed,
    @calendar.HolidayCalendar::empty(),
    @calendar.Unadjusted,
  ).unwrap()
  assert_true(bond.coupon_rate() == 0.04)
  assert_true(bond.notional_amount() == 1000.0)
  assert_eq(bond.cash_flow_count().unwrap(), 3)
}

///|
test "callable bond exposes exercise dates" {
  let bond = FixedRateBond::new(
    @types.Date::new(2025, 1, 1).unwrap(),
    @types.Date::new(2028, 1, 1).unwrap(),
    1000.0,
    0.04,
    @calendar.Annual,
    @calendar.Actual365Fixed,
    @calendar.HolidayCalendar::empty(),
    @calendar.Unadjusted,
  ).unwrap()
  let call_date = @types.Date::new(2026, 1, 1).unwrap()
  let callable = CallableBond::new(bond, [CallExercise::new(call_date, 101.0)]).unwrap()
  assert_eq(callable.exercise_count(), 1)
  assert_true(callable.has_exercise_on(call_date))
}
