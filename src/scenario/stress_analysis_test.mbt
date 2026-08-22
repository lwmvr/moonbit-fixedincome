///|
test "stress summary counts breaches and extrema" {
  let summary = summarize_stress(
    [StressResult::new(100.0, 99.0), StressResult::new(100.0, 103.0)],
    2.0,
  ).unwrap()
  assert_eq(summary.breach_count, 1)
  assert_true(summary.worst_change == -1.0)
  assert_true(has_loss_breach(summary))
}

///|
test "loss budget reports remaining amount" {
  let summary = summarize_stress([StressResult::new(100.0, 96.0)], 10.0).unwrap()
  assert_true(loss_budget_remaining(summary, 10.0).unwrap() == 6.0)
}
