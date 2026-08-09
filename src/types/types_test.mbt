///|
fn assert_true(value : Bool) -> Unit raise Error {
  assert_eq(value, true)
}

///|
test "date rejects an invalid calendar day" {
  let result = Date::new(2024, 2, 30)
  match result {
    Ok(_) => fail("an invalid date must be rejected")
    Err(_) => ()
  }
}

///|
test "date compares and counts days across a leap day" {
  let start = Date::new(2024, 2, 28).unwrap()
  let end = Date::new(2024, 3, 1).unwrap()
  assert_eq(start.days_until(end), 2)
  assert_true(start < end)
}

///|
test "money keeps minor units and currency" {
  let amount = Money::new("CNY", 12345, 2).unwrap()
  assert_eq(amount.currency(), "CNY")
  assert_eq(amount.minor_units(), 12345L)
  assert_eq(amount.scale(), 2)
}

///|
test "money rejects mismatched currencies" {
  let cny = Money::new("CNY", 100, 2).unwrap()
  let usd = Money::new("USD", 100, 2).unwrap()
  match cny.checked_add(usd) {
    Ok(_) => fail("currency mismatch must be rejected")
    Err(_) => ()
  }
}

///|
test "rate accepts finite values and tolerance compares close doubles" {
  let rate = Rate::new(0.035).unwrap()
  assert_true(rate.value() > 0.03)
  assert_true(Tolerance::new(0.000001).is_close(1.0, 1.0000005))
}
