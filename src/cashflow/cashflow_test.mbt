///|
test "fixed coupon cash flows include coupons and final principal" {
  let schedule = @calendar.generate_schedule(
    @types.Date::new(2024, 1, 1).unwrap(),
    @types.Date::new(2025, 1, 1).unwrap(),
    @calendar.SemiAnnual,
    @calendar.Actual365Fixed,
    @calendar.HolidayCalendar::empty(),
    @calendar.Unadjusted,
  ).unwrap()
  let flows = fixed_coupon_cash_flows(schedule, 1000.0, 0.04).unwrap()
  assert_eq(flows.length(), 3)
  assert_eq(flows[0].kind, Interest)
  assert_eq(flows[1].kind, Interest)
  assert_eq(flows[2].kind, Principal)
  assert_true(
    @types.Tolerance::new(0.0000001).is_close(flows[2].amount, 1000.0),
  )
}

///|
test "equal principal amortization closes the balance" {
  let schedule = @calendar.generate_schedule(
    @types.Date::new(2024, 1, 1).unwrap(),
    @types.Date::new(2025, 1, 1).unwrap(),
    @calendar.Quarterly,
    @calendar.Actual365Fixed,
    @calendar.HolidayCalendar::empty(),
    @calendar.Unadjusted,
  ).unwrap()
  let payments = equal_principal_schedule(schedule, 1200.0, 0.08, []).unwrap()
  assert_eq(payments.length(), 4)
  assert_true(
    @types.Tolerance::new(0.0000001).is_close(payments[3].balance, 0.0),
  )
  assert_true(payments[0].principal > 0.0)
}

///|
test "prepayment is recorded as a separate principal flow" {
  let schedule = @calendar.generate_schedule(
    @types.Date::new(2024, 1, 1).unwrap(),
    @types.Date::new(2025, 1, 1).unwrap(),
    @calendar.SemiAnnual,
    @calendar.Actual365Fixed,
    @calendar.HolidayCalendar::empty(),
    @calendar.Unadjusted,
  ).unwrap()
  let prepayment = [
    Prepayment::new(@types.Date::new(2024, 7, 1).unwrap(), 200.0),
  ]
  let payments = equal_principal_schedule(schedule, 1000.0, 0.04, prepayment).unwrap()
  assert_true(payments[0].prepayment > 0.0)
}

///|
test "accrued interest follows the selected period fraction" {
  let period = @calendar.SchedulePeriod::new(
    @types.Date::new(2024, 1, 1).unwrap(),
    @types.Date::new(2024, 7, 1).unwrap(),
    @types.Date::new(2024, 7, 1).unwrap(),
    182.0 / 365.0,
  )
  let accrued = accrued_interest(
    1000.0,
    0.06,
    period,
    @types.Date::new(2024, 4, 1).unwrap(),
    @calendar.Actual365Fixed,
  )
  assert_true(accrued > 14.0 && accrued < 16.0)
}

///|
fn assert_true(value : Bool) -> Unit raise Error {
  assert_eq(value, true)
}
