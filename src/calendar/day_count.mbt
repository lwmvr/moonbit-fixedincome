///|
pub(all) enum DayCount {
  Actual360
  Actual365Fixed
  ActualActual
  Thirty360US
  ThirtyE360
} derive(Eq, @debug.Debug)

///|
pub fn year_fraction(
  start : @types.Date,
  end : @types.Date,
  convention : DayCount,
) -> Double {
  let days = start.days_until(end)
  match convention {
    Actual360 => days.to_double() / 360.0
    Actual365Fixed => days.to_double() / 365.0
    ActualActual =>
      days.to_double() / (if start.is_leap_year() { 366.0 } else { 365.0 })
    Thirty360US => thirty_360(start, end, false).to_double() / 360.0
    ThirtyE360 => thirty_360(start, end, true).to_double() / 360.0
  }
}

///|
fn thirty_360(start : @types.Date, end : @types.Date, european : Bool) -> Int {
  let start_day = if european { Int::min(start.day(), 30) } else { start.day() }
  let end_day = if european {
    Int::min(end.day(), 30)
  } else if start_day == 30 && end.day() == 31 {
    30
  } else {
    end.day()
  }
  360 * (end.year() - start.year()) +
  30 * (end.month() - start.month()) +
  end_day -
  start_day
}
