///|
test "duration approximation gives a negative price change for a rate rise" {
  let change = price_change_from_duration(100.0, 4.0, 20.0, 0.01).unwrap()
  assert_true(change < 0.0)
}

///|
test "weighted duration uses present values as weights" {
  let result = duration_weighted_value([
    { present_value: 100.0, duration: 2.0, convexity: 4.0 },
    { present_value: 300.0, duration: 6.0, convexity: 12.0 },
  ])
  assert_true(@types.Tolerance::new(0.000001).is_close(result, 5.0))
}
