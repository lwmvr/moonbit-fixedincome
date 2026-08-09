///|
pub(all) struct AmortizingLoan {
  start : @types.Date
  maturity : @types.Date
  principal : Double
  annual_rate : Double
  frequency : @calendar.Frequency
  day_count : @calendar.DayCount
  calendar : @calendar.HolidayCalendar
  convention : @calendar.BusinessDayConvention
} derive(@debug.Debug)

///|
pub fn AmortizingLoan::new(
  start : @types.Date,
  maturity : @types.Date,
  principal : Double,
  annual_rate : Double,
  frequency : @calendar.Frequency,
  day_count : @calendar.DayCount,
  calendar : @calendar.HolidayCalendar,
  convention : @calendar.BusinessDayConvention,
) -> Result[AmortizingLoan, @types.DomainError] {
  if principal <= 0.0 || annual_rate < 0.0 || maturity <= start {
    return Err(@types.InvalidMoney)
  }
  Ok({
    start,
    maturity,
    principal,
    annual_rate,
    frequency,
    day_count,
    calendar,
    convention,
  })
}

///|
pub fn AmortizingLoan::equal_principal_payments(
  self : AmortizingLoan,
  prepayments : Array[@cashflow.Prepayment],
) -> Result[Array[@cashflow.LoanPayment], @types.DomainError] {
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
      @cashflow.equal_principal_schedule(
        schedule,
        self.principal,
        self.annual_rate,
        prepayments,
      )
    Err(error) => Err(error)
  }
}

///|
pub fn AmortizingLoan::equal_payment_payments(
  self : AmortizingLoan,
  prepayments : Array[@cashflow.Prepayment],
) -> Result[Array[@cashflow.LoanPayment], @types.DomainError] {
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
      @cashflow.equal_payment_schedule(
        schedule,
        self.principal,
        self.annual_rate,
        prepayments,
      )
    Err(error) => Err(error)
  }
}
