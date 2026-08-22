///|
pub fn FloatingRateNote::cash_flows_with_rule(
  self : FloatingRateNote,
  rule : @cashflow.FloatingRateRule,
  reference_rates : Array[Double],
) -> Result[Array[@cashflow.CashFlow], @types.DomainError] {
  let schedule = @calendar.generate_schedule(
    self.start,
    self.maturity,
    self.frequency,
    self.day_count,
    self.calendar,
    self.convention,
  )
  match schedule {
    Err(error) => Err(error)
    Ok(periods) => {
      if periods.length() != reference_rates.length() {
        return Err(@types.InvalidSchedule)
      }
      let flows = []
      for index in 0..<periods.length() {
        let period = periods[index]
        match
          rule.coupon_amount(
            reference_rates[index],
            self.notional,
            period.year_fraction,
          ) {
          Err(error) => return Err(error)
          Ok(amount) =>
            flows.push(
              @cashflow.CashFlow::new(
                period.payment_date,
                amount,
                @cashflow.Interest,
                "floating reset coupon",
              ).unwrap(),
            )
        }
      }
      let last = periods[periods.length() - 1]
      flows.push(
        @cashflow.CashFlow::new(
          last.payment_date,
          self.notional,
          @cashflow.Principal,
          "floating maturity",
        ).unwrap(),
      )
      Ok(flows)
    }
  }
}
