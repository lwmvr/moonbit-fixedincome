///|
test "instrument lifecycle identifies active settlement dates" {
  let issue = @types.Date::new(2025, 1, 1).unwrap()
  let maturity = @types.Date::new(2027, 1, 1).unwrap()
  let lifecycle = InstrumentLifecycle::new(issue, maturity).unwrap()
  assert_true(lifecycle.is_active(@types.Date::new(2026, 6, 1).unwrap()))
  assert_true(!lifecycle.is_active(maturity))
}

///|
test "instrument lifecycle rejects a maturity before issue" {
  match
    InstrumentLifecycle::new(
      @types.Date::new(2027, 1, 1).unwrap(),
      @types.Date::new(2025, 1, 1).unwrap(),
    ) {
    Ok(_) => fail("maturity must be after issue")
    Err(_) => ()
  }
}
