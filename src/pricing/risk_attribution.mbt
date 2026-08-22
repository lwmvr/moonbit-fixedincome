///|
pub(all) struct AttributionReport {
  base : Double
  shocked : Double
  change : Double
  relative : Double
} derive(@debug.Debug)

///|
pub fn parallel_attribution(
  cash_flows : Array[@cashflow.CashFlow],
  curve : @curve.DiscountCurve,
  shock : Double,
) -> Result[AttributionReport, @types.DomainError] {
  match parallel_rate_sensitivity(cash_flows, curve, shock) {
    Err(error) => Err(error)
    Ok(result) =>
      Ok({
        base: result.base_value,
        shocked: result.shocked_value,
        change: result.shocked_value - result.base_value,
        relative: result.relative_change,
      })
  }
}
