///|
pub(all) struct RiskMetrics {
  macaulay_duration : Double
  modified_duration : Double
  convexity : Double
} derive(@debug.Debug)

///|
pub fn risk_metrics(
  cash_flows : Array[@cashflow.CashFlow],
  reference_date : @types.Date,
  yield_rate : Double,
) -> Result[RiskMetrics, @types.DomainError] {
  let mut value = 0.0
  let mut weighted_time = 0.0
  let mut weighted_convexity = 0.0
  for cash_flow in cash_flows {
    let time = reference_date.days_until(cash_flow.payment_date).to_double() /
      365.0
    let denominator = 1.0 + yield_rate * time
    if time <= 0.0 || denominator <= 0.0 {
      return Err(@types.InvalidSchedule)
    }
    let discounted = cash_flow.amount / denominator
    value = value + discounted
    weighted_time = weighted_time + time * discounted
    weighted_convexity = weighted_convexity + time * (time + 1.0) * discounted
  }
  if value <= 0.0 {
    return Err(@types.InvalidMoney)
  }
  let macaulay = weighted_time / value
  Ok({
    macaulay_duration: macaulay,
    modified_duration: macaulay / (1.0 + yield_rate),
    convexity: weighted_convexity /
    (value * (1.0 + yield_rate) * (1.0 + yield_rate)),
  })
}

///|
pub fn clean_price(dirty_price : Double, accrued_interest : Double) -> Double {
  dirty_price - accrued_interest
}
