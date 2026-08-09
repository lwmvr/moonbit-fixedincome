///|
/// A simple-rate market quote used to construct an initial discount curve.
pub(all) struct SimpleRateQuote {
  maturity : @types.Date
  annual_rate : Double
} derive(@debug.Debug)

///|
/// Convert a simple-rate quote into a discount factor for the quote horizon.
pub fn simple_rate_discount_factor(
  reference_date : @types.Date,
  maturity : @types.Date,
  annual_rate : Double,
) -> Result[Double, @types.DomainError] {
  let years = reference_date.days_until(maturity).to_double() / 365.0
  if years <= 0.0 ||
    annual_rate.is_nan() ||
    annual_rate.is_inf() ||
    1.0 + annual_rate * years <= 0.0 {
    return Err(@types.InvalidSchedule)
  }
  Ok(1.0 / (1.0 + annual_rate * years))
}

///|
/// Bootstrap a piecewise discount-factor curve from simple-rate quotes.
pub fn bootstrap_simple_rates(
  reference_date : @types.Date,
  quotes : Array[SimpleRateQuote],
) -> Result[PiecewiseCurve, @types.DomainError] {
  if quotes.length() == 0 {
    return Err(@types.InvalidSchedule)
  }
  let nodes = []
  let mut previous = reference_date
  for quote in quotes {
    if quote.maturity <= previous {
      return Err(@types.InvalidSchedule)
    }
    match
      simple_rate_discount_factor(
        reference_date,
        quote.maturity,
        quote.annual_rate,
      ) {
      Ok(factor) => nodes.push((quote.maturity, factor))
      Err(error) => return Err(error)
    }
    previous = quote.maturity
  }
  PiecewiseCurve::new(reference_date, nodes)
}

///|
/// Validate that quoted discount factors do not increase with maturity.
pub fn is_non_increasing(nodes : Array[(@types.Date, Double)]) -> Bool {
  if nodes.length() < 2 {
    return true
  }
  for index in 1..<nodes.length() {
    if nodes[index].1 > nodes[index - 1].1 {
      return false
    }
  }
  true
}
