///|
pub fn stress_flat_curve(
  cash_flows : Array[@cashflow.CashFlow],
  base_curve : @curve.FlatCurve,
  shift : Double,
) -> Result[StressResult, @types.DomainError] {
  let base_result = @pricing.present_value(
    cash_flows,
    @curve.DiscountCurve::flat(base_curve),
  )
  let shocked_curve = @curve.FlatCurve::new(
    base_curve.reference_date,
    base_curve.annual_rate + shift,
  )
  match (base_result, shocked_curve) {
    (Ok(base), Ok(curve)) =>
      match
        @pricing.present_value(cash_flows, @curve.DiscountCurve::flat(curve)) {
        Ok(shocked) =>
          Ok({
            base_value: base.value,
            shocked_value: shocked.value,
            absolute_change: shocked.value - base.value,
            relative_change: (shocked.value - base.value) / base.value,
          })
        Err(error) => Err(error)
      }
    (Err(error), _) => Err(error)
    (_, Err(error)) => Err(error)
  }
}
