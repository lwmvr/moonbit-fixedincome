///|
pub(all) enum Frequency {
  Annual
  SemiAnnual
  Quarterly
  Monthly
  Custom(Int)
} derive(Eq, @debug.Debug)

///|
pub(all) struct SchedulePeriod {
  start : @types.Date
  end : @types.Date
  payment_date : @types.Date
  year_fraction : Double
} derive(@debug.Debug)

///|
pub fn SchedulePeriod::new(
  start : @types.Date,
  end : @types.Date,
  payment_date : @types.Date,
  year_fraction : Double,
) -> SchedulePeriod {
  { start, end, payment_date, year_fraction }
}

///|
pub fn generate_schedule(
  start : @types.Date,
  end : @types.Date,
  frequency : Frequency,
  day_count : DayCount,
  calendar : HolidayCalendar,
  convention : BusinessDayConvention,
) -> Result[Array[SchedulePeriod], @types.DomainError] {
  let months = frequency_months(frequency)
  if months <= 0 || end <= start {
    return Err(@types.invalid_schedule_error())
  }
  let periods = []
  let mut period_start = start
  let mut period_end = period_start.add_months(months)
  while period_end < end {
    periods.push({
      start: period_start,
      end: period_end,
      payment_date: calendar.adjust(period_end, convention).unwrap(),
      year_fraction: year_fraction(period_start, period_end, day_count),
    })
    period_start = period_end
    period_end = period_end.add_months(months)
  }
  periods.push({
    start: period_start,
    end,
    payment_date: calendar.adjust(end, convention).unwrap(),
    year_fraction: year_fraction(period_start, end, day_count),
  })
  Ok(periods)
}

///|
fn frequency_months(frequency : Frequency) -> Int {
  match frequency {
    Annual => 12
    SemiAnnual => 6
    Quarterly => 3
    Monthly => 1
    Custom(months) => months
  }
}
