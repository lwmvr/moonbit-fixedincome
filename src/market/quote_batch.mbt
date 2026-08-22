///|
pub(all) struct QuoteBatch {
  quotes : Array[MarketQuote]
} derive(@debug.Debug)

///|
pub fn QuoteBatch::new(
  quotes : Array[MarketQuote],
) -> Result[QuoteBatch, @types.DomainError] {
  if quotes.length() == 0 {
    return Err(@types.EmptyCashFlowBook)
  }
  for index in 0..<quotes.length() {
    for previous in 0..<index {
      if quotes[previous].maturity() >= quotes[index].maturity() {
        return Err(@types.InvalidSchedule)
      }
    }
  }
  Ok({ quotes, })
}

///|
pub fn QuoteBatch::quotes(self : QuoteBatch) -> Array[MarketQuote] {
  self.quotes
}

///|
pub fn QuoteBatch::count(self : QuoteBatch) -> Int {
  self.quotes.length()
}

///|
pub fn QuoteBatch::reference_date(self : QuoteBatch) -> @types.Date {
  self.quotes[0]
  .maturity()
  .add_days(-self.quotes[0].maturity().days_until(self.quotes[0].maturity()))
}

///|
pub fn QuoteBatch::discount_curve(
  self : QuoteBatch,
  reference : @types.Date,
) -> Result[@curve.DiscountCurve, @types.DomainError] {
  let nodes = []
  for quote in self.quotes {
    match quote.discount_factor(reference) {
      Ok(value) => nodes.push((quote.maturity(), value))
      Err(error) => return Err(error)
    }
  }
  match @curve.PiecewiseCurve::new(reference, nodes) {
    Ok(curve) => Ok(@curve.DiscountCurve::piecewise(curve))
    Err(error) => Err(error)
  }
}

///|
pub fn QuoteBatch::minimum_factor(
  self : QuoteBatch,
  reference : @types.Date,
) -> Result[Double, @types.DomainError] {
  match self.discount_curve(reference) {
    Err(error) => Err(error)
    Ok(_) => {
      let mut minimum = 1.0
      for quote in self.quotes {
        match quote.discount_factor(reference) {
          Ok(value) => minimum = Double::min(minimum, value)
          Err(error) => return Err(error)
        }
      }
      Ok(minimum)
    }
  }
}
