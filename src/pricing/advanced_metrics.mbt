///|
pub fn dv01(
  cash_flows : Array[@cashflow.CashFlow],
  curve : @curve.DiscountCurve,
) -> Result[Double, @types.DomainError] {
  match parallel_rate_sensitivity(cash_flows, curve, 0.0001) {
    Ok(result) => Ok(result.dv01.abs())
    Err(error) => Err(error)
  }
}

///|
pub(all) struct CashFlowMatchResult {
  matched_amount : Double
  target_amount : Double
  residual : Double
} derive(@debug.Debug)

///|
pub fn cash_flow_match(
  source : Array[@cashflow.CashFlow],
  target : Array[@cashflow.CashFlow],
) -> Result[CashFlowMatchResult, @types.DomainError] {
  if target.length() == 0 {
    return Err(@types.EmptyCashFlowBook)
  }
  let mut matched = 0.0
  let mut target_total = 0.0
  for wanted in target {
    target_total = target_total + wanted.amount
    for candidate in source {
      if candidate.payment_date == wanted.payment_date {
        matched = matched + candidate.amount
      }
    }
  }
  Ok({
    matched_amount: matched,
    target_amount: target_total,
    residual: matched - target_total,
  })
}
