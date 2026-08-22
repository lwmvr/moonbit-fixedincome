///|
pub(all) struct InstrumentLifecycle {
  issue_date : @types.Date
  maturity_date : @types.Date
} derive(@debug.Debug)

///|
pub fn InstrumentLifecycle::new(
  issue_date : @types.Date,
  maturity_date : @types.Date,
) -> Result[InstrumentLifecycle, @types.DomainError] {
  if maturity_date <= issue_date {
    Err(@types.InvalidSchedule)
  } else {
    Ok({ issue_date, maturity_date })
  }
}

///|
pub fn InstrumentLifecycle::issue_date(
  self : InstrumentLifecycle,
) -> @types.Date {
  self.issue_date
}

///|
pub fn InstrumentLifecycle::maturity_date(
  self : InstrumentLifecycle,
) -> @types.Date {
  self.maturity_date
}

///|
pub fn InstrumentLifecycle::is_active(
  self : InstrumentLifecycle,
  date : @types.Date,
) -> Bool {
  date >= self.issue_date && date < self.maturity_date
}

///|
pub fn InstrumentLifecycle::days_remaining(
  self : InstrumentLifecycle,
  date : @types.Date,
) -> Int {
  if date >= self.maturity_date {
    0
  } else {
    date.days_until(self.maturity_date)
  }
}
