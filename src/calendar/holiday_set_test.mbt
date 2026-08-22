///|
test "holiday calendar can extend its set and find the next business day" {
  let saturday = @types.Date::new(2025, 5, 3).unwrap()
  let monday = @types.Date::new(2025, 5, 5).unwrap()
  let calendar = HolidayCalendar::empty().add_holiday(monday)
  assert_true(calendar.holidays_count() == 1)
  assert_eq(
    calendar.next_business_day(saturday),
    @types.Date::new(2025, 5, 6).unwrap(),
  )
}
