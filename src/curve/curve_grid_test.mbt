///|
test "curve grid interpolates between validated nodes" {
  let first = @types.Date::new(2026, 1, 1).unwrap()
  let second = @types.Date::new(2027, 1, 1).unwrap()
  let grid = CurveGrid::new([first, second], [0.95, 0.90]).unwrap()
  let value = grid.interpolate(@types.Date::new(2026, 7, 1).unwrap()).unwrap()
  assert_true(value < 0.95 && value > 0.90)
}

///|
test "curve grid rejects nonmonotone factors" {
  match
    CurveGrid::new(
      [
        @types.Date::new(2026, 1, 1).unwrap(),
        @types.Date::new(2027, 1, 1).unwrap(),
      ],
      [0.90, 0.95],
    ) {
    Ok(_) => fail("factors must be nonincreasing")
    Err(_) => ()
  }
}
