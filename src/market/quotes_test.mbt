///|
test "quote batch builds a monotone discount curve" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let first = MarketQuote::new(
    "1Y",
    @curve.CurveQuote::simple_rate(@types.Date::new(2026, 1, 1).unwrap(), 0.04).unwrap(),
  ).unwrap()
  let second = MarketQuote::new(
    "2Y",
    @curve.CurveQuote::simple_rate(@types.Date::new(2027, 1, 1).unwrap(), 0.045).unwrap(),
  ).unwrap()
  let batch = QuoteBatch::new([first, second]).unwrap()
  assert_eq(batch.count(), 2)
  assert_true(batch.minimum_factor(reference).unwrap() < 1.0)
}

///|
test "quote batch rejects duplicate maturities" {
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let first = MarketQuote::new(
    "a",
    @curve.CurveQuote::simple_rate(date, 0.04).unwrap(),
  ).unwrap()
  let second = MarketQuote::new(
    "b",
    @curve.CurveQuote::simple_rate(date, 0.05).unwrap(),
  ).unwrap()
  match QuoteBatch::new([first, second]) {
    Ok(_) => fail("duplicate maturity must fail")
    Err(_) => ()
  }
}
