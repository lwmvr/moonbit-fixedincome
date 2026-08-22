///|
/// A position groups an instrument cash-flow stream with a holding quantity.
pub(all) struct PortfolioPosition {
  label : String
  quantity : Double
  cash_flows : Array[@cashflow.CashFlow]
} derive(@debug.Debug)

///|
pub fn PortfolioPosition::new(
  label : String,
  quantity : Double,
  cash_flows : Array[@cashflow.CashFlow],
) -> PortfolioPosition {
  { label, quantity, cash_flows, }
}

///|
/// The aggregate value returned by portfolio pricing.
pub(all) struct PortfolioValue {
  value : Double
  position_count : Int
} derive(@debug.Debug)

///|
/// Price every position against the same abstract discount curve.
pub fn portfolio_present_value(
  positions : Array[PortfolioPosition],
  curve : @curve.DiscountCurve,
) -> Result[PortfolioValue, @types.DomainError] {
  let mut total = 0.0
  for position in positions {
    if position.quantity <= 0.0 ||
      position.quantity.is_nan() ||
      position.quantity.is_inf() {
      return Err(@types.InvalidMoney)
    }
    match @pricing.present_value(position.cash_flows, curve) {
      Ok(value) => total = total + value.value * position.quantity
      Err(error) => return Err(error)
    }
  }
  Ok({ value: total, position_count: positions.length() })
}
