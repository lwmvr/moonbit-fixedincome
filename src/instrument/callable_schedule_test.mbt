///|
test "exercise schedule chooses the first valid call after settlement" {
  let schedule = ExerciseSchedule::new([
    ExerciseEvent::call(@types.Date::new(2026, 1, 1).unwrap(), 101.0),
    ExerciseEvent::put(@types.Date::new(2027, 1, 1).unwrap(), 99.0),
  ]).unwrap()
  let selected = schedule
    .first_after(@types.Date::new(2025, 12, 31).unwrap())
    .unwrap()
  assert_eq(selected.price(), 101.0)
}

///|
test "exercise schedule rejects duplicate or unordered dates" {
  match
    ExerciseSchedule::new([
      ExerciseEvent::call(@types.Date::new(2026, 1, 1).unwrap(), 101.0),
      ExerciseEvent::put(@types.Date::new(2025, 1, 1).unwrap(), 99.0),
    ]) {
    Ok(_) => fail("exercise dates must be ordered")
    Err(_) => ()
  }
}
