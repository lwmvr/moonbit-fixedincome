///|
pub fn rank_stress_results(
  results : Array[StressResult],
) -> Array[StressResult] {
  let ranked = results.copy()
  for index in 1..<ranked.length() {
    let mut cursor = index
    while cursor > 0 &&
          ranked[cursor].absolute_change.abs() >
          ranked[cursor - 1].absolute_change.abs() {
      let temp = ranked[cursor]
      ranked[cursor] = ranked[cursor - 1]
      ranked[cursor - 1] = temp
      cursor = cursor - 1
    }
  }
  ranked
}

///|
pub fn stress_change_total(results : Array[StressResult]) -> Double {
  let mut total = 0.0
  for result in results {
    total = total + result.absolute_change
  }
  total
}

///|
pub fn stress_with_limit(
  results : Array[StressResult],
  limit : Double,
) -> Result[Array[StressResult], @types.DomainError] {
  if limit < 0.0 || limit.is_nan() || limit.is_inf() {
    return Err(@types.InvalidSchedule)
  }
  let selected = []
  for result in results {
    if result.absolute_change.abs() <= limit {
      selected.push(result)
    }
  }
  Ok(selected)
}

///|
pub fn scenario_value_range(
  results : Array[StressResult],
) -> Result[(Double, Double), @types.DomainError] {
  if results.length() == 0 {
    return Err(@types.EmptyCashFlowBook)
  }
  let mut low = results[0].shocked_value
  let mut high = low
  for result in results {
    low = Double::min(low, result.shocked_value)
    high = Double::max(high, result.shocked_value)
  }
  Ok((low, high))
}
