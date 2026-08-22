///|
pub(all) enum BusinessDayConvention {
  Following
  ModifiedFollowing
  Preceding
  ModifiedPreceding
  Unadjusted
} derive(Eq, @debug.Debug)

///|
pub struct HolidayCalendar {
  holidays : Array[@types.Date]
} derive(@debug.Debug)

///|
pub fn HolidayCalendar::empty() -> HolidayCalendar {
  { holidays: [] }
}

///|
pub fn HolidayCalendar::new(holidays : Array[@types.Date]) -> HolidayCalendar {
  { holidays, }
}

///|
pub fn HolidayCalendar::add_holiday(
  self : HolidayCalendar,
  holiday : @types.Date,
) -> HolidayCalendar {
  let holidays = self.holidays.copy()
  if !self.is_holiday(holiday) {
    holidays.push(holiday)
  }
  HolidayCalendar::new(holidays)
}

///|
pub fn HolidayCalendar::holidays_count(self : HolidayCalendar) -> Int {
  self.holidays.length()
}

///|
pub fn HolidayCalendar::next_business_day(
  self : HolidayCalendar,
  date : @types.Date,
) -> @types.Date {
  self.move_to_business_day(date, 1)
}

///|
pub fn HolidayCalendar::is_holiday(
  self : HolidayCalendar,
  date : @types.Date,
) -> Bool {
  for holiday in self.holidays {
    if holiday == date {
      return true
    }
  }
  false
}

///|
pub fn HolidayCalendar::is_business_day(
  self : HolidayCalendar,
  date : @types.Date,
) -> Bool {
  date.weekday() < 5 && !self.is_holiday(date)
}

///|
pub fn HolidayCalendar::adjust(
  self : HolidayCalendar,
  date : @types.Date,
  convention : BusinessDayConvention,
) -> Result[@types.Date, @types.DomainError] {
  if convention == Unadjusted || self.is_business_day(date) {
    return Ok(date)
  }
  match convention {
    Following => Ok(self.move_to_business_day(date, 1))
    Preceding => Ok(self.move_to_business_day(date, -1))
    ModifiedFollowing => {
      let following = self.move_to_business_day(date, 1)
      if following.month() != date.month() {
        Ok(self.move_to_business_day(date, -1))
      } else {
        Ok(following)
      }
    }
    ModifiedPreceding => {
      let preceding = self.move_to_business_day(date, -1)
      if preceding.month() != date.month() {
        Ok(self.move_to_business_day(date, 1))
      } else {
        Ok(preceding)
      }
    }
    Unadjusted => Ok(date)
  }
}

///|
fn HolidayCalendar::move_to_business_day(
  self : HolidayCalendar,
  date : @types.Date,
  direction : Int,
) -> @types.Date {
  let mut current = date
  while !self.is_business_day(current) {
    current = current.add_days(direction)
  }
  current
}
