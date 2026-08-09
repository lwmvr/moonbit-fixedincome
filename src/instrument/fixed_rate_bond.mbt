///|
pub(all) struct FixedRateBond {
  start : @types.Date
  maturity : @types.Date
  notional : Double
  coupon : Double
  frequency : @calendar.Frequency
  day_count : @calendar.DayCount
  calendar : @calendar.HolidayCalendar
  convention : @calendar.BusinessDayConvention
} derive(@debug.Debug)

///|
pub fn FixedRateBond::new(
  start : @types.Date,
  maturity : @types.Date,
  notional : Double,
  coupon : Double,
  frequency : @calendar.Frequency,
  day_count : @calendar.DayCount,
  calendar : @calendar.HolidayCalendar,
  convention : @calendar.BusinessDayConvention,
) -> Result[FixedRateBond, @types.DomainError] {
  if notional <= 0.0 || coupon < 0.0 || maturity <= start {
    return Err(@types.InvalidMoney)
  }
  Ok({
    start,
    maturity,
    notional,
    coupon,
    frequency,
    day_count,
    calendar,
    convention,
  })
}

///|
pub fn FixedRateBond::cash_flows(
  self : FixedRateBond,
) -> Result[Array[@cashflow.CashFlow], @types.DomainError] {
  let schedule_result = @calendar.generate_schedule(
    self.start,
    self.maturity,
    self.frequency,
    self.day_count,
    self.calendar,
    self.convention,
  )
  match schedule_result {
    Ok(schedule) =>
      @cashflow.fixed_coupon_cash_flows(schedule, self.notional, self.coupon)
    Err(error) => Err(error)
  }
}
