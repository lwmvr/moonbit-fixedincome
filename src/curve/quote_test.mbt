///|
test "simple rate quote converts to a discount factor" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let maturity = @types.Date::new(2026, 1, 1).unwrap()
  let quote = CurveQuote::simple_rate(maturity, 0.05).unwrap()
  let factor = quote.discount_factor(reference).unwrap()
  assert_true(factor > 0.94 && factor < 0.96)
}

///|
test "curve quote rejects a maturity before the reference date" {
  match
    CurveQuote::from_discount_factor(
      @types.Date::new(2024, 1, 1).unwrap(),
      0.95,
    )
    .unwrap()
    .discount_factor(@types.Date::new(2025, 1, 1).unwrap()) {
    Ok(_) => fail("quote maturity must be after reference")
    Err(_) => ()
  }
}
