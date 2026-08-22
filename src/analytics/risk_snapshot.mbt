///|
pub(all) struct RiskSnapshot {
  market_value : Double
  duration : Double
  convexity : Double
  dv01 : Double
  key_rate_count : Int
} derive(@debug.Debug)

///|
pub fn risk_snapshot(
  cash_flows : Array[@cashflow.CashFlow],
  reference_date : @types.Date,
  yield_rate : Double,
  curve : @curve.DiscountCurve,
  key_rates : Array[Double],
) -> Result[RiskSnapshot, @types.DomainError] {
  match @pricing.curve_metrics(cash_flows, reference_date, yield_rate) {
    Err(error) => Err(error)
    Ok(metrics) =>
      match @pricing.dv01(cash_flows, curve) {
        Err(error) => Err(error)
        Ok(value) =>
          Ok({
            market_value: metrics.present_value,
            duration: metrics.duration,
            convexity: metrics.convexity,
            dv01: value,
            key_rate_count: key_rates.length(),
          })
      }
  }
}

///|
pub fn RiskSnapshot::market_value(self : RiskSnapshot) -> Double {
  self.market_value
}

///|
pub fn RiskSnapshot::duration(self : RiskSnapshot) -> Double {
  self.duration
}

///|
pub fn RiskSnapshot::convexity(self : RiskSnapshot) -> Double {
  self.convexity
}

///|
pub fn RiskSnapshot::dv01(self : RiskSnapshot) -> Double {
  self.dv01
}

///|
pub fn RiskSnapshot::key_rate_count(self : RiskSnapshot) -> Int {
  self.key_rate_count
}
