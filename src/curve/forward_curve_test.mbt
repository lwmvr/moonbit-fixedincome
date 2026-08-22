///|
test "forward rate is zero on a flat zero curve" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let start = @types.Date::new(2025, 7, 1).unwrap()
  let end = @types.Date::new(2026, 1, 1).unwrap()
  let curve = DiscountCurve::flat(FlatCurve::new(reference, 0.0).unwrap())
  assert_true(
    @types.Tolerance::new(0.000001).is_close(
      forward_rate(curve, start, end).unwrap(),
      0.0,
    ),
  )
}

///|
test "zero rate rejects the reference date" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let curve = DiscountCurve::flat(FlatCurve::new(reference, 0.04).unwrap())
  match zero_rate(curve, reference) {
    Ok(_) => fail("zero rate at reference is undefined")
    Err(_) => ()
  }
}
