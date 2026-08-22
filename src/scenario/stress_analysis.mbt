///|
pub(all) struct StressSummary {
  count : Int
  worst_change : Double
  best_change : Double
  average_change : Double
  breach_count : Int
} derive(@debug.Debug)

///|
pub fn summarize_stress(
  results : Array[StressResult],
  limit : Double,
) -> Result[StressSummary, @types.DomainError] {
  if results.length() == 0 || limit < 0.0 || limit.is_nan() || limit.is_inf() {
    return Err(@types.InvalidSchedule)
  }
  let mut worst = results[0].absolute_change
  let mut best = worst
  let mut total = 0.0
  let mut breaches = 0
  for result in results {
    worst = Double::min(worst, result.absolute_change)
    best = Double::max(best, result.absolute_change)
    total = total + result.absolute_change
    if result.absolute_change.abs() > limit {
      breaches = breaches + 1
    }
  }
  Ok({
    count: results.length(),
    worst_change: worst,
    best_change: best,
    average_change: total / results.length().to_double(),
    breach_count: breaches,
  })
}

///|
pub fn loss_budget_remaining(
  summary : StressSummary,
  budget : Double,
) -> Result[Double, @types.DomainError] {
  if budget < 0.0 || budget.is_nan() || budget.is_inf() {
    return Err(@types.InvalidMoney)
  }
  Ok(budget - summary.worst_change.abs())
}

///|
pub fn has_loss_breach(summary : StressSummary) -> Bool {
  summary.breach_count > 0
}
