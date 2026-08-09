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
