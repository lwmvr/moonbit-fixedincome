///|
test "simple-rate quotes bootstrap into discount nodes" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let maturity = @types.Date::new(2025, 1, 1).unwrap()
  let curve = bootstrap_simple_rates(reference, [
    { maturity, annual_rate: 0.05 },
  ]).unwrap()
  let factor = curve.discount_factor(maturity).unwrap()
  assert_true(factor < 0.96 && factor > 0.94)
}

///|
test "bootstrap rejects a quote before the reference date" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let earlier = @types.Date::new(2023, 12, 1).unwrap()
  match
    bootstrap_simple_rates(reference, [{ maturity: earlier, annual_rate: 0.05 }]) {
    Err(error) => assert_eq(error, @types.InvalidSchedule)
    Ok(_) => fail("expected invalid quote")
  }
}
