///|
test "stress matrix returns one result per parallel shift" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let maturity = @types.Date::new(2025, 1, 1).unwrap()
  let flows = [
    @cashflow.CashFlow::new(maturity, 1000.0, @cashflow.Principal, "maturity").unwrap(),
  ]
  let curve = @curve.FlatCurve::new(reference, 0.04).unwrap()
  let results = stress_flat_curve_matrix(flows, curve, [-0.01, 0.0, 0.01]).unwrap()
  assert_eq(results.length(), 3)
  assert_true(results[0].shocked_value > results[2].shocked_value)
}

///|
test "stress matrix rejects an invalid rate shift" {
  let reference = @types.Date::new(2024, 1, 1).unwrap()
  let curve = @curve.FlatCurve::new(reference, 0.04).unwrap()
  match stress_flat_curve_matrix([], curve, [-1.1]) {
    Err(error) => assert_eq(error, @types.NonFiniteRate)
    Ok(_) => fail("expected invalid shift")
  }
}
