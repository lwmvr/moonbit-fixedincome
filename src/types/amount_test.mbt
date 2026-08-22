///|
test "money allocation conserves minor units" {
  let amount = Money::new("CNY", 100L, 2).unwrap()
  let pieces = amount.allocate(3).unwrap()
  assert_eq(pieces.length(), 3)
  assert_eq(
    pieces[0].minor_units() + pieces[1].minor_units() + pieces[2].minor_units(),
    100L,
  )
}

///|
test "money scale conversion rejects a lossy downscale" {
  let amount = Money::new("CNY", 101L, 2).unwrap()
  match amount.scaled_to(1) {
    Ok(_) => fail("lossy scale conversion must fail")
    Err(error) => assert_eq(error, IncompatibleScale)
  }
}
