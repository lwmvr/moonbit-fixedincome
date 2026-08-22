///|
pub fn quote_spread(
  first : MarketQuote,
  second : MarketQuote,
  reference : @types.Date,
) -> Result[Double, @types.DomainError] {
  let first_factor = first.discount_factor(reference)
  let second_factor = second.discount_factor(reference)
  match (first_factor, second_factor) {
    (Ok(a), Ok(b)) => Ok(1.0 / b - 1.0 - (1.0 / a - 1.0))
    (Err(error), _) => Err(error)
    (_, Err(error)) => Err(error)
  }
}

///|
pub fn shifted_quote(
  quote : MarketQuote,
  shift : Double,
) -> Result[MarketQuote, @types.DomainError] {
  if shift.is_nan() || shift.is_inf() {
    return Err(@types.NonFiniteRate)
  }
  let rate = match quote.quote.kind {
    @curve.SimpleRate(value) => value + shift
    @curve.DiscountFactor(value) => 1.0 / value - 1.0 + shift
  }
  MarketQuote::new(
    quote.name,
    @curve.CurveQuote::simple_rate(quote.maturity(), rate).unwrap(),
  )
}

///|
pub fn quote_names(quotes : Array[MarketQuote]) -> Array[String] {
  let names = []
  for quote in quotes {
    names.push(quote.name())
  }
  names
}

///|
pub fn quote_maturities(quotes : Array[MarketQuote]) -> Array[@types.Date] {
  let dates = []
  for quote in quotes {
    dates.push(quote.maturity())
  }
  dates
}

///|
pub fn quote_average_factor(
  quotes : Array[MarketQuote],
  reference : @types.Date,
) -> Result[Double, @types.DomainError] {
  if quotes.length() == 0 {
    return Err(@types.EmptyCashFlowBook)
  }
  let mut total = 0.0
  for quote in quotes {
    match quote.discount_factor(reference) {
      Ok(value) => total = total + value
      Err(error) => return Err(error)
    }
  }
  Ok(total / quotes.length().to_double())
}
