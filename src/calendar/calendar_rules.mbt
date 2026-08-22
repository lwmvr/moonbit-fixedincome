///|
pub fn is_month_end(date : @types.Date) -> Bool {
  date.add_days(1).month() != date.month()
}

///|
pub fn is_quarter_end(date : @types.Date) -> Bool {
  is_month_end(date) && date.month() % 3 == 0
}

///|
pub fn is_year_end(date : @types.Date) -> Bool {
  date.month() == 12 && date.day() == 31
}

///|
pub fn days_in_year(date : @types.Date) -> Int {
  if date.is_leap_year() {
    366
  } else {
    365
  }
}

///|
pub fn days_to_year_end(date : @types.Date) -> Int {
  date.days_until(@types.Date::new(date.year() + 1, 1, 1).unwrap())
}

///|
pub fn dates_in_month(
  year : Int,
  month : Int,
) -> Result[Array[@types.Date], @types.DomainError] {
  let first = @types.Date::new(year, month, 1)
  match first {
    Err(error) => Err(error)
    Ok(value) => {
      let dates = []
      let mut date = value
      while date.month() == month {
        dates.push(date)
        date = date.add_days(1)
      }
      Ok(dates)
    }
  }
}

///|
pub fn business_dates_in_month(
  calendar : HolidayCalendar,
  year : Int,
  month : Int,
) -> Result[Array[@types.Date], @types.DomainError] {
  match dates_in_month(year, month) {
    Err(error) => Err(error)
    Ok(dates) => {
      let result = []
      for date in dates {
        if calendar.is_business_day(date) {
          result.push(date)
        }
      }
      Ok(result)
    }
  }
}

///|
pub fn first_business_day(
  calendar : HolidayCalendar,
  year : Int,
  month : Int,
) -> Result[@types.Date, @types.DomainError] {
  match business_dates_in_month(calendar, year, month) {
    Ok(dates) =>
      if dates.length() == 0 {
        Err(@types.InvalidSchedule)
      } else {
        Ok(dates[0])
      }
    Err(error) => Err(error)
  }
}

///|
pub fn last_business_day(
  calendar : HolidayCalendar,
  year : Int,
  month : Int,
) -> Result[@types.Date, @types.DomainError] {
  match business_dates_in_month(calendar, year, month) {
    Ok(dates) =>
      if dates.length() == 0 {
        Err(@types.InvalidSchedule)
      } else {
        Ok(dates[dates.length() - 1])
      }
    Err(error) => Err(error)
  }
}
