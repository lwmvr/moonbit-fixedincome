///|
pub(all) struct PresentValueResult {
  value : Double
  cash_flow_count : Int
} derive(@debug.Debug)

///|
pub fn present_value(
  cash_flows : Array[@cashflow.CashFlow],
  curve : @curve.DiscountCurve,
) -> Result[PresentValueResult, @types.DomainError] {
  let reference = curve.reference_date()
  let mut value = 0.0
  for cash_flow in cash_flows {
    if cash_flow.payment_date <= reference {
      return Err(@types.InvalidSchedule)
    }
    match curve.discount_factor(cash_flow.payment_date) {
      Ok(factor) => value = value + cash_flow.amount * factor
      Err(error) => return Err(error)
    }
  }
  Ok({ value, cash_flow_count: cash_flows.length() })
}
