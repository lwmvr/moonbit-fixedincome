///|
test "quote utilities calculate spreads and names" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let first = MarketQuote::new(
    "a",
    @curve.CurveQuote::simple_rate(@types.Date::new(2026, 1, 1).unwrap(), 0.04).unwrap(),
  ).unwrap()
  let second = MarketQuote::new(
    "b",
    @curve.CurveQuote::simple_rate(@types.Date::new(2027, 1, 1).unwrap(), 0.05).unwrap(),
  ).unwrap()
  assert_true(quote_spread(first, second, reference).unwrap() > 0.0)
  assert_eq(quote_names([first, second])[0], "a")
}

///|
test "shifted quote changes its discount factor" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let quote = MarketQuote::new(
    "a",
    @curve.CurveQuote::simple_rate(@types.Date::new(2026, 1, 1).unwrap(), 0.04).unwrap(),
  ).unwrap()
  let shifted = shifted_quote(quote, 0.01).unwrap()
  assert_true(
    shifted.discount_factor(reference).unwrap() <
    quote.discount_factor(reference).unwrap(),
  )
}
