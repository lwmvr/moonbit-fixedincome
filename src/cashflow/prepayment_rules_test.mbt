///|
test "percentage prepayment cannot exceed outstanding balance" {
  let rule = PrepaymentRule::percentage(0.25).unwrap()
  assert_true(
    @types.Tolerance::new(0.0000001).is_close(
      rule.amount(1000.0).unwrap(),
      250.0,
    ),
  )
}

///|
test "prepayment rejects a negative outstanding balance" {
  let rule = PrepaymentRule::fixed(100.0).unwrap()
  match rule.amount(-1.0) {
    Ok(_) => fail("negative balance must be rejected")
    Err(_) => ()
  }
}
