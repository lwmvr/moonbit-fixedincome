///|
pub(all) struct YieldResult {
  yield_rate : Double
  iterations : Int
  residual : Double
  converged : Bool
} derive(@debug.Debug)

///|
pub fn yield_to_maturity(
  cash_flows : Array[@cashflow.CashFlow],
  price : Double,
  reference_date : @types.Date,
  lower_bound : Double,
  upper_bound : Double,
) -> Result[YieldResult, @types.DomainError] {
  if price <= 0.0 || lower_bound <= -1.0 || upper_bound <= lower_bound {
    return Err(@types.InvalidSchedule)
  }
  let mut low = lower_bound
  let mut high = upper_bound
  let mut iterations = 0
  let mut mid = 0.0
  let mut residual = 0.0
  let mut converged = false
  while iterations < 100 {
    mid = (low + high) / 2.0
    let pv = simple_yield_pv(cash_flows, reference_date, mid)
    residual = pv - price
    if residual.abs() < 0.0000001 {
      converged = true
      break
    }
    if residual > 0.0 {
      low = mid
    } else {
      high = mid
    }
    iterations = iterations + 1
  }
  Ok({ yield_rate: mid, iterations, residual, converged })
}

///|
fn simple_yield_pv(
  cash_flows : Array[@cashflow.CashFlow],
  reference_date : @types.Date,
  yield_rate : Double,
) -> Double {
  let mut value = 0.0
  for cash_flow in cash_flows {
    let years = reference_date.days_until(cash_flow.payment_date).to_double() /
      365.0
    value = value + cash_flow.amount / (1.0 + yield_rate * years)
  }
  value
}
