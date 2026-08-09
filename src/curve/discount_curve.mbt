///|
pub(all) enum DiscountCurve {
  Flat(FlatCurve)
  Piecewise(PiecewiseCurve)
} derive(@debug.Debug)

///|
pub fn DiscountCurve::flat(curve : FlatCurve) -> DiscountCurve {
  Flat(curve)
}

///|
pub fn DiscountCurve::piecewise(curve : PiecewiseCurve) -> DiscountCurve {
  Piecewise(curve)
}

///|
pub fn DiscountCurve::reference_date(self : DiscountCurve) -> @types.Date {
  match self {
    Flat(curve) => curve.reference_date
    Piecewise(curve) => curve.reference_date
  }
}

///|
pub fn DiscountCurve::discount_factor(
  self : DiscountCurve,
  date : @types.Date,
) -> Result[Double, @types.DomainError] {
  match self {
    Flat(curve) => curve.discount_factor(date)
    Piecewise(curve) => curve.discount_factor(date)
  }
}

///|
/// Shift every quoted rate or discount-factor node by a parallel scenario.
pub fn DiscountCurve::parallel_shift(
  self : DiscountCurve,
  shift : Double,
) -> Result[DiscountCurve, @types.DomainError] {
  if shift.is_nan() || shift.is_inf() {
    return Err(@types.NonFiniteRate)
  }
  match self {
    Flat(curve) =>
      match FlatCurve::new(curve.reference_date, curve.annual_rate + shift) {
        Ok(shifted) => Ok(Flat(shifted))
        Err(error) => Err(error)
      }
    Piecewise(curve) => {
      let shifted_nodes = []
      for node in curve.nodes {
        let horizon = curve.reference_date.days_until(node.0).to_double() /
          365.0
        if horizon <= 0.0 {
          shifted_nodes.push((node.0, node.1))
        } else {
          let shifted = node.1 / (1.0 + shift * horizon)
          shifted_nodes.push((node.0, shifted))
        }
      }
      match PiecewiseCurve::new(curve.reference_date, shifted_nodes) {
        Ok(shifted) => Ok(Piecewise(shifted))
        Err(error) => Err(error)
      }
    }
  }
}
