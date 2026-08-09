///|
/// Evaluate a collection of parallel shifts against one base flat curve.
pub fn stress_flat_curve_matrix(
  cash_flows : Array[@cashflow.CashFlow],
  base_curve : @curve.FlatCurve,
  shifts : Array[Double],
) -> Result[Array[StressResult], @types.DomainError] {
  let results = []
  for shift in shifts {
    if shift.is_nan() || shift.is_inf() {
      return Err(@types.NonFiniteRate)
    }
    match stress_flat_curve(cash_flows, base_curve, shift) {
      Ok(result) => results.push(result)
      Err(error) => return Err(error)
    }
  }
  Ok(results)
}
