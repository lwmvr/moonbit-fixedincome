///|
test "business day sequence skips weekends and holidays" {
  let holiday = @types.Date::new(2025, 5, 5).unwrap()
  let calendar = HolidayCalendar::new([holiday])
  let dates = business_day_sequence(
    calendar,
    @types.Date::new(2025, 5, 2).unwrap(),
    2,
  ).unwrap()
  assert_eq(dates[0], @types.Date::new(2025, 5, 6).unwrap())
  assert_eq(dates[1], @types.Date::new(2025, 5, 7).unwrap())
}

///|
test "business day shift supports negative movement" {
  let date = shift_business_days(
    HolidayCalendar::empty(),
    @types.Date::new(2025, 5, 5).unwrap(),
    -1,
  )
  assert_eq(date, @types.Date::new(2025, 5, 2).unwrap())
}
