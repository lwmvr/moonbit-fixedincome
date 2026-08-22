///|
pub(all) enum QuoteKind {
  SimpleRate(Double)
  DiscountFactor(Double)
} derive(@debug.Debug)

///|
pub(all) struct CurveQuote {
  maturity : @types.Date
  kind : QuoteKind
} derive(@debug.Debug)

///|
pub fn CurveQuote::simple_rate(
  maturity : @types.Date,
  rate : Double,
) -> Result[CurveQuote, @types.DomainError] {
  if rate.is_nan() || rate.is_inf() || rate <= -1.0 {
    Err(@types.NonFiniteRate)
  } else {
    Ok({ maturity, kind: SimpleRate(rate) })
  }
}

///|
pub fn CurveQuote::from_discount_factor(
  maturity : @types.Date,
  factor : Double,
) -> Result[CurveQuote, @types.DomainError] {
  if factor.is_nan() || factor.is_inf() || factor <= 0.0 {
    Err(@types.InvalidSchedule)
  } else {
    Ok({ maturity, kind: DiscountFactor(factor) })
  }
}

///|
pub fn CurveQuote::maturity(self : CurveQuote) -> @types.Date {
  self.maturity
}

///|
pub fn CurveQuote::discount_factor(
  self : CurveQuote,
  reference_date : @types.Date,
) -> Result[Double, @types.DomainError] {
  let years = reference_date.days_until(self.maturity).to_double() / 365.0
  if years <= 0.0 {
    return Err(@types.InvalidSchedule)
  }
  match self.kind {
    SimpleRate(rate) => Ok(1.0 / (1.0 + rate * years))
    DiscountFactor(factor) => Ok(factor)
  }
}
