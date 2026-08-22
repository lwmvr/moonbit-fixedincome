///|
test "periodic compounding discounts a rate by a fractional year" {
  let convention = Compounding::periodic(2).unwrap()
  let factor = convention.accumulation_factor(0.05, 1.5)
  assert_true(Tolerance::new(0.000001).is_close(factor, 1.0768904))
}

///|
test "simple compounding accepts zero and negative rates" {
  let simple = Compounding::simple()
  assert_true(Tolerance::new(0.000001).is_close(
    simple.accumulation_factor(0.0, 2.0),
    1.0,
  ))
  assert_true(simple.accumulation_factor(-0.02, 1.0) < 1.0)
}

///|
test "periodic compounding rejects a nonpositive frequency" {
  match Compounding::periodic(0) {
    Ok(_) => fail("frequency must be positive")
    Err(_) => ()
  }
}
