///|
test "bootstrap nodes expose zero rates and factors" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let nodes = bootstrap_nodes(reference, [
    CurveQuote::simple_rate(@types.Date::new(2026, 1, 1).unwrap(), 0.04).unwrap(),
    CurveQuote::simple_rate(@types.Date::new(2027, 1, 1).unwrap(), 0.045).unwrap(),
  ]).unwrap()
  assert_eq(nodes.length(), 2)
  assert_true(bootstrap_average_rate(nodes) > 0.03)
  assert_true(
    bootstrap_discount_factors(nodes)[0] > bootstrap_discount_factors(nodes)[1],
  )
}
