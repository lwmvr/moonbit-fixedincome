///|
pub(all) struct ScenarioOutcome {
  label : String
  probability : Double
  value : Double
} derive(@debug.Debug)

///|
pub fn ScenarioOutcome::new(
  label : String,
  probability : Double,
  value : Double,
) -> ScenarioOutcome {
  { label, probability, value }
}

///|
pub fn ScenarioOutcome::label(self : ScenarioOutcome) -> String {
  self.label
}

///|
pub(all) struct ScenarioTree {
  outcomes : Array[ScenarioOutcome]
} derive(@debug.Debug)

///|
pub fn ScenarioTree::new(
  outcomes : Array[ScenarioOutcome],
) -> Result[ScenarioTree, @types.DomainError] {
  if outcomes.length() == 0 {
    return Err(@types.InvalidSchedule)
  }
  let mut total = 0.0
  for index in 0..<outcomes.length() {
    let outcome = outcomes[index]
    if outcome.label.is_empty() ||
      outcome.probability < 0.0 ||
      outcome.probability > 1.0 ||
      outcome.value.is_nan() ||
      outcome.value.is_inf() {
      return Err(@types.InvalidSchedule)
    }
    for previous in 0..<index {
      if outcomes[previous].label == outcome.label {
        return Err(@types.InvalidSchedule)
      }
    }
    total = total + outcome.probability
  }
  if !Double::is_close(
      total,
      1.0,
      absolute_tolerance=0.000001,
      relative_tolerance=0.000001,
    ) {
    Err(@types.InvalidSchedule)
  } else {
    Ok({ outcomes, })
  }
}

///|
pub fn ScenarioTree::outcome_count(self : ScenarioTree) -> Int {
  self.outcomes.length()
}

///|
pub fn ScenarioTree::expected_value(self : ScenarioTree) -> Double {
  let mut total = 0.0
  for outcome in self.outcomes {
    total = total + outcome.probability * outcome.value
  }
  total
}

///|
pub fn ScenarioTree::worst_value(self : ScenarioTree) -> Double {
  let mut result = self.outcomes[0].value
  for outcome in self.outcomes {
    result = Double::min(result, outcome.value)
  }
  result
}

///|
pub fn ScenarioTree::best_value(self : ScenarioTree) -> Double {
  let mut result = self.outcomes[0].value
  for outcome in self.outcomes {
    result = Double::max(result, outcome.value)
  }
  result
}
