///|
pub fn accrued_interest(
  notional : Double,
  annual_coupon : Double,
  period : @calendar.SchedulePeriod,
  settlement : @types.Date,
  day_count : @calendar.DayCount,
) -> Double {
  if settlement <= period.start {
    return 0.0
  }
  let effective = if settlement >= period.end { period.end } else { settlement }
  notional *
  annual_coupon *
  @calendar.year_fraction(period.start, effective, day_count)
}
