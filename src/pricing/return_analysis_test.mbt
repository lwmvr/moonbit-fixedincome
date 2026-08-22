///|
test "weighted average life uses principal events only" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let first = @types.Date::new(2026, 1, 1).unwrap()
  let second = @types.Date::new(2027, 1, 1).unwrap()
  let result = weighted_average_life(
    [
      @cashflow.CashFlow::new(first, 10.0, @cashflow.Interest, "coupon").unwrap(),
      @cashflow.CashFlow::new(second, 100.0, @cashflow.Principal, "principal").unwrap(),
    ],
    reference,
  ).unwrap()
  assert_true(result > 1.9 && result < 2.1)
}

///|
test "price and break-even yield invert each other" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let flows = [
    @cashflow.CashFlow::new(date, 105.0, @cashflow.Principal, "redemption").unwrap(),
  ]
  let price = price_from_yield(flows, reference, 0.05).unwrap()
  let yield_rate = break_even_yield(flows, reference, price).unwrap()
  assert_true(@types.Tolerance::new(0.000001).is_close(yield_rate, 0.05))
}

///|
test "holding return rejects a nonpositive purchase price" {
  match simple_holding_return(0.0, 100.0, 1.0) {
    Ok(_) => fail("price must be positive")
    Err(_) => ()
  }
}
