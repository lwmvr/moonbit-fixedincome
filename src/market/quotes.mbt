///|
pub(all) struct MarketQuote {
  name : String
  quote : @curve.CurveQuote
} derive(@debug.Debug)

///|
pub fn MarketQuote::new(
  name : String,
  quote : @curve.CurveQuote,
) -> Result[MarketQuote, @types.DomainError] {
  if name.is_empty() {
    Err(@types.InvalidSchedule)
  } else {
    Ok({ name, quote })
  }
}

///|
pub fn MarketQuote::name(self : MarketQuote) -> String {
  self.name
}

///|
pub fn MarketQuote::maturity(self : MarketQuote) -> @types.Date {
  self.quote.maturity()
}

///|
pub fn MarketQuote::discount_factor(
  self : MarketQuote,
  reference : @types.Date,
) -> Result[Double, @types.DomainError] {
  self.quote.discount_factor(reference)
}
