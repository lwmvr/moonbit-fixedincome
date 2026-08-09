///|
pub struct Rate(Double) derive(Eq, @debug.Debug)

///|
pub struct Tolerance(Double) derive(Eq, @debug.Debug)

///|
pub fn Rate::new(value : Double) -> Result[Rate, DomainError] {
  if value.is_nan() || value.is_inf() {
    return Err(NonFiniteRate)
  }
  Ok(Rate(value))
}

///|
pub fn Rate::value(self : Rate) -> Double {
  self.0
}

///|
pub fn Tolerance::new(value : Double) -> Tolerance {
  Tolerance(value.abs())
}

///|
pub fn Tolerance::is_close(
  self : Tolerance,
  left : Double,
  right : Double,
) -> Bool {
  Double::is_close(
    left,
    right,
    absolute_tolerance=self.0,
    relative_tolerance=self.0,
  )
}
