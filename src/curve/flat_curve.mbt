///|
pub(all) struct FlatCurve {
  reference_date : @types.Date
  annual_rate : Double
} derive(@debug.Debug)

///|
pub fn FlatCurve::new(
  reference_date : @types.Date,
  annual_rate : Double,
) -> Result[FlatCurve, @types.DomainError] {
  if annual_rate.is_nan() || annual_rate.is_inf() || annual_rate <= -1.0 {
    return Err(@types.NonFiniteRate)
  }
  Ok({ reference_date, annual_rate })
}

///|
pub fn FlatCurve::discount_factor(
  self : FlatCurve,
  date : @types.Date,
) -> Result[Double, @types.DomainError] {
  let years = self.reference_date.days_until(date).to_double() / 365.0
  if years < 0.0 {
    return Err(@types.InvalidSchedule)
  }
  Ok(1.0 / (1.0 + self.annual_rate * years))
}
