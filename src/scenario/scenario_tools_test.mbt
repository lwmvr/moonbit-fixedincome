///|
test "stress results rank by absolute change" {
  let results = [StressResult::new(100.0, 99.0), StressResult::new(100.0, 95.0)]
  let ranked = rank_stress_results(results)
  assert_true(ranked[0].absolute_change == -5.0)
}

///|
test "stress range rejects an empty result" {
  match scenario_value_range([]) {
    Ok(_) => fail("empty stress results have no range")
    Err(_) => ()
  }
}
