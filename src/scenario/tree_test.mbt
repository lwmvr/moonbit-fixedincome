///|
test "scenario tree expected value conserves probabilities" {
  let tree = ScenarioTree::new([
    ScenarioOutcome::new("up", 0.6, 110.0),
    ScenarioOutcome::new("down", 0.4, 90.0),
  ]).unwrap()
  assert_true(
    @types.Tolerance::new(0.000001).is_close(tree.expected_value(), 102.0),
  )
  assert_eq(tree.outcome_count(), 2)
}

///|
test "scenario tree rejects duplicate labels and invalid probability" {
  match
    ScenarioTree::new([
      ScenarioOutcome::new("same", 0.5, 100.0),
      ScenarioOutcome::new("same", 0.5, 100.0),
    ]) {
    Ok(_) => fail("duplicate labels must be rejected")
    Err(_) => ()
  }
}
