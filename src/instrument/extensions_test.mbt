///|
test "floating rate note projects coupon cash flows from a reference rate" {
  let note = FloatingRateNote::new(
    @types.Date::new(2024, 1, 1).unwrap(),
    @types.Date::new(2025, 1, 1).unwrap(),
    1000.0,
    0.01,
    @calendar.SemiAnnual,
    @calendar.Actual365Fixed,
    @calendar.HolidayCalendar::empty(),
    @calendar.Unadjusted,
  ).unwrap()
  let flows = note.cash_flows(0.03).unwrap()
  assert_eq(flows.length(), 3)
  assert_true(flows[0].amount > 19.0)
  assert_eq(flows[2].kind, @cashflow.Principal)
}

///|
test "callable bond exposes the first exercise price" {
  let bond = FixedRateBond::new(
    @types.Date::new(2024, 1, 1).unwrap(),
    @types.Date::new(2026, 1, 1).unwrap(),
    1000.0,
    0.04,
    @calendar.SemiAnnual,
    @calendar.Actual365Fixed,
    @calendar.HolidayCalendar::empty(),
    @calendar.Unadjusted,
  ).unwrap()
  let first_call = @types.Date::new(2025, 1, 1).unwrap()
  let callable = CallableBond::new(bond, [{ date: first_call, price: 1010.0 }]).unwrap()
  let exercise = callable.first_call().unwrap()
  assert_eq(exercise.date, first_call)
  assert_eq(exercise.price, 1010.0)
}

///|
test "cash-flow tree calculates probability weighted amount" {
  let date = @types.Date::new(2025, 1, 1).unwrap()
  let tree = CashFlowTree::new([
    { date, amount: 100.0, probability: 0.4, label: "down" },
    { date, amount: 110.0, probability: 0.6, label: "base" },
  ]).unwrap()
  assert_true(
    @types.Tolerance::new(0.000001).is_close(tree.expected_amount(), 106.0),
  )
  assert_eq(tree.materialize().unwrap().length(), 2)
}

///|
fn assert_true(value : Bool) -> Unit raise Error {
  assert_eq(value, true)
}
