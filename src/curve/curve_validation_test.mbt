///|
test "curve validation accepts increasing dates and factors" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let nodes = [
    (@types.Date::new(2025, 7, 1).unwrap(), 0.98),
    (@types.Date::new(2026, 1, 1).unwrap(), 0.95),
  ]
  assert_eq(validate_curve_nodes(reference, nodes).unwrap(), 2)
}

///|
test "curve validation rejects an increasing discount factor" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  match
    validate_curve_nodes(reference, [
      (@types.Date::new(2025, 7, 1).unwrap(), 0.95),
      (@types.Date::new(2026, 1, 1).unwrap(), 0.98),
    ]) {
    Ok(_) => fail("discount factors must not increase")
    Err(_) => ()
  }
}
