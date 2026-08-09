///|
fn assert_true(value : Bool) -> Unit raise Error {
  assert_eq(value, true)
}

///|
test "calendar adjusts a weekend and a holiday" {
  let holiday = @types.Date::new(2024, 5, 6).unwrap()
  let calendar = HolidayCalendar::new([holiday])
  let date = @types.Date::new(2024, 5, 4).unwrap()
  let adjusted = calendar.adjust(date, ModifiedFollowing).unwrap()
  assert_eq(adjusted, @types.Date::new(2024, 5, 7).unwrap())
}

///|
test "day count actual 360 counts leap day" {
  let start = @types.Date::new(2024, 2, 28).unwrap()
  let end = @types.Date::new(2024, 3, 1).unwrap()
  let fraction = year_fraction(start, end, Actual360)
  assert_true(@types.Tolerance::new(0.0000001).is_close(fraction, 2.0 / 360.0))
}

///|
test "schedule creates semiannual periods and adjusted payments" {
  let start = @types.Date::new(2024, 1, 31).unwrap()
  let end = @types.Date::new(2025, 1, 31).unwrap()
  let schedule = generate_schedule(
    start,
    end,
    SemiAnnual,
    Actual365Fixed,
    HolidayCalendar::empty(),
    Unadjusted,
  ).unwrap()
  assert_eq(schedule.length(), 2)
  assert_eq(schedule[0].start, start)
  assert_eq(schedule[1].end, end)
}
