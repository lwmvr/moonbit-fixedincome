///|
/// Component totals for an instrument's cash-flow stream.
pub(all) struct CashFlowSummary {
  total : Double
  interest : Double
  principal : Double
  prepayment : Double
  fee : Double
  count : Int
} derive(@debug.Debug)

///|
/// Summarize cash-flow amounts by their contractual kind.
pub fn summarize(cash_flows : Array[CashFlow]) -> CashFlowSummary {
  let mut total = 0.0
  let mut interest = 0.0
  let mut principal = 0.0
  let mut prepayment = 0.0
  let mut fee = 0.0
  for cash_flow in cash_flows {
    total = total + cash_flow.amount
    match cash_flow.kind {
      Interest => interest = interest + cash_flow.amount
      Principal => principal = principal + cash_flow.amount
      Prepayment => prepayment = prepayment + cash_flow.amount
      Fee => fee = fee + cash_flow.amount
    }
  }
  { total, interest, principal, prepayment, fee, count: cash_flows.length() }
}

///|
/// Return only flows matching one contractual component.
pub fn filter_kind(
  cash_flows : Array[CashFlow],
  kind : CashFlowKind,
) -> Array[CashFlow] {
  let filtered = []
  for cash_flow in cash_flows {
    if cash_flow.kind == kind {
      filtered.push(cash_flow)
    }
  }
  filtered
}

///|
/// Shift every cash-flow amount by a scalar, preserving dates and labels.
pub fn scale_cash_flows(
  cash_flows : Array[CashFlow],
  factor : Double,
) -> Result[Array[CashFlow], @types.DomainError] {
  if factor.is_nan() || factor.is_inf() {
    return Err(@types.InvalidMoney)
  }
  let scaled = []
  for cash_flow in cash_flows {
    scaled.push(
      CashFlow::new(
        cash_flow.payment_date,
        cash_flow.amount * factor,
        cash_flow.kind,
        cash_flow.label,
      ).unwrap(),
    )
  }
  Ok(scaled)
}
