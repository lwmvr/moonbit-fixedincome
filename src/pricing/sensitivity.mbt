///|
/// Value changes under a parallel curve-rate scenario.
pub(all) struct CurveSensitivity {
  base_value : Double
  shocked_value : Double
  dv01 : Double
  relative_change : Double
} derive(@debug.Debug)

///|
/// Compute the one-basis-point value impact from a positive parallel shift.
pub fn parallel_rate_sensitivity(
  cash_flows : Array[@cashflow.CashFlow],
  curve : @curve.DiscountCurve,
  shock : Double,
) -> Result[CurveSensitivity, @types.DomainError] {
  if shock <= 0.0 || shock.is_nan() || shock.is_inf() {
    return Err(@types.InvalidSchedule)
  }
  let base = match present_value(cash_flows, curve) {
    Ok(result) => result.value
    Err(error) => return Err(error)
  }
  let shifted_curve = match curve.parallel_shift(shock) {
    Ok(value) => value
    Err(error) => return Err(error)
  }
  let shocked = match present_value(cash_flows, shifted_curve) {
    Ok(result) => result.value
    Err(error) => return Err(error)
  }
  if base == 0.0 {
    return Err(@types.InvalidMoney)
  }
  Ok({
    base_value: base,
    shocked_value: shocked,
    dv01: (base - shocked) * 0.0001 / shock,
    relative_change: (shocked - base) / base,
  })
}
