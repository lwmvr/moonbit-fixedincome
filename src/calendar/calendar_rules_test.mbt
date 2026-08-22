///|
test "calendar rules identify month quarter and year ends" {
  let month_end_date = @types.Date::new(2025, 3, 31).unwrap()
  assert_true(is_month_end(month_end_date))
  assert_true(is_quarter_end(month_end_date))
  assert_true(!is_year_end(month_end_date))
  assert_true(is_year_end(@types.Date::new(2025, 12, 31).unwrap()))
}

///|
test "calendar rules enumerate February leap days" {
  let dates = dates_in_month(2024, 2).unwrap()
  assert_eq(dates.length(), 29)
  assert_eq(dates[28].day(), 29)
}

///|
test "calendar rules find first and last business days" {
  let calendar = HolidayCalendar::empty()
  assert_eq(first_business_day(calendar, 2025, 5).unwrap().day(), 1)
  assert_eq(last_business_day(calendar, 2025, 5).unwrap().day(), 30)
}
