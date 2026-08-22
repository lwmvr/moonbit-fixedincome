///|
test "floating rule applies spread and floor" {
  let rule = FloatingRateRule::new(-0.005, 0.02, None).unwrap()
  let coupon = rule.coupon_rate(0.01)
  assert_true(@types.Tolerance::new(0.0000001).is_close(coupon, 0.02))
}

///|
test "floating rule applies a cap after the floor" {
  let rule = FloatingRateRule::new(0.01, 0.0, Some(0.03)).unwrap()
  assert_true(@types.Tolerance::new(0.0000001).is_close(
    rule.coupon_rate(0.05),
    0.03,
  ))
}
