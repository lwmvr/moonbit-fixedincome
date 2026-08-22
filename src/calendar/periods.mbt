///|
pub fn business_days_between(
  calendar : HolidayCalendar,
  start : @types.Date,
  end : @types.Date,
) -> Int {
  let direction = if end >= start { 1 } else { -1 }
  let mut date = start
  let mut count = 0
  while date != end {
    date = date.add_days(direction)
    if calendar.is_business_day(date) {
      count = count + direction
    }
  }
  count
}

///|
pub fn business_day_sequence(
  calendar : HolidayCalendar,
  start : @types.Date,
  count : Int,
) -> Result[Array[@types.Date], @types.DomainError] {
  if count < 0 {
    return Err(@types.InvalidSchedule)
  }
  let dates = []
  let mut date = start
  for _ in 0..<count {
    date = calendar.next_business_day(date.add_days(1))
    dates.push(date)
  }
  Ok(dates)
}

///|
pub fn shift_business_days(
  calendar : HolidayCalendar,
  date : @types.Date,
  days : Int,
) -> @types.Date {
  let mut current = date
  let direction = if days >= 0 { 1 } else { -1 }
  for _ in 0..<days.abs() {
    current = current.add_days(direction)
    while !calendar.is_business_day(current) {
      current = current.add_days(direction)
    }
  }
  current
}

///|
pub fn month_end(date : @types.Date) -> @types.Date {
  let next = date.add_months(1)
  next.add_days(-next.day())
}

///|
pub fn quarter_end(date : @types.Date) -> @types.Date {
  let month = date.month()
  let end_month = ((month - 1) / 3 + 1) * 3
  month_end(date.add_months(end_month - month))
}
