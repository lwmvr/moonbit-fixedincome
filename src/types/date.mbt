///|
pub struct Date {
  year : Int
  month : Int
  day : Int
} derive(Eq, @debug.Debug)

///|
pub fn Date::new(
  year : Int,
  month : Int,
  day : Int,
) -> Result[Date, DomainError] {
  if month < 1 || month > 12 {
    return Err(InvalidDate)
  }
  let max_day = days_in_month(year, month)
  if day < 1 || day > max_day {
    return Err(InvalidDate)
  }
  Ok({ year, month, day })
}

///|
pub fn Date::year(self : Date) -> Int {
  self.year
}

///|
pub fn Date::month(self : Date) -> Int {
  self.month
}

///|
pub fn Date::day(self : Date) -> Int {
  self.day
}

///|
pub fn Date::days_until(self : Date, other : Date) -> Int {
  serial_day(other) - serial_day(self)
}

///|
pub fn Date::is_leap_year(self : Date) -> Bool {
  is_leap_year(self.year)
}

///|
fn is_leap_year(year : Int) -> Bool {
  year % 400 == 0 || (year % 4 == 0 && year % 100 != 0)
}

///|
fn days_in_month(year : Int, month : Int) -> Int {
  match month {
    2 => if is_leap_year(year) { 29 } else { 28 }
    4 | 6 | 9 | 11 => 30
    _ => 31
  }
}

///|
fn serial_day(date : Date) -> Int {
  let adjusted_year = if date.month <= 2 { date.year - 1 } else { date.year }
  let era = if adjusted_year >= 0 {
    adjusted_year / 400
  } else {
    (adjusted_year - 399) / 400
  }
  let year_of_era = adjusted_year - era * 400
  let month_prime = date.month + (if date.month > 2 { -3 } else { 9 })
  let day_of_year = (153 * month_prime + 2) / 5 + date.day - 1
  let day_of_era = year_of_era * 365 +
    year_of_era / 4 -
    year_of_era / 100 +
    day_of_year
  era * 146097 + day_of_era
}

///|
pub impl Compare for Date with fn compare(self, other : Date) -> Int {
  serial_day(self).compare(serial_day(other))
}
