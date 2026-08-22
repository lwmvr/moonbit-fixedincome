///|
pub(all) struct Contribution {
  label : String
  value : Double
  share : Double
} derive(@debug.Debug)

///|
pub fn portfolio_contributions(
  positions : Array[PortfolioPosition],
  curve : @curve.DiscountCurve,
) -> Result[Array[Contribution], @types.DomainError] {
  let values = []
  let mut total = 0.0
  for position in positions {
    if position.quantity <= 0.0 ||
      position.quantity.is_nan() ||
      position.quantity.is_inf() {
      return Err(@types.InvalidMoney)
    }
    match @pricing.present_value(position.cash_flows, curve) {
      Err(error) => return Err(error)
      Ok(result) => {
        let value = result.value * position.quantity
        values.push((position.label, value))
        total = total + value
      }
    }
  }
  let contributions = []
  for value in values {
    contributions.push({
      label: value.0,
      value: value.1,
      share: if total == 0.0 {
        0.0
      } else {
        value.1 / total
      },
    })
  }
  Ok(contributions)
}
