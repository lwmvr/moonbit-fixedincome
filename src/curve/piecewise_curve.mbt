///|
pub(all) struct PiecewiseCurve {
  reference_date : @types.Date
  nodes : Array[(@types.Date, Double)]
} derive(@debug.Debug)

///|
pub fn PiecewiseCurve::new(
  reference_date : @types.Date,
  nodes : Array[(@types.Date, Double)],
) -> Result[PiecewiseCurve, @types.DomainError] {
  if nodes.length() == 0 {
    return Err(@types.InvalidSchedule)
  }
  let mut previous = reference_date
  for node in nodes {
    if node.0 < previous || node.1.is_nan() || node.1.is_inf() || node.1 <= 0.0 {
      return Err(@types.InvalidSchedule)
    }
    previous = node.0
  }
  Ok({ reference_date, nodes })
}

///|
pub fn PiecewiseCurve::discount_factor(
  self : PiecewiseCurve,
  date : @types.Date,
) -> Result[Double, @types.DomainError] {
  if date < self.reference_date || date > self.nodes[self.nodes.length() - 1].0 {
    return Err(@types.InvalidSchedule)
  }
  for index in 0..<self.nodes.length() {
    let node = self.nodes[index]
    if date == node.0 {
      return Ok(node.1)
    }
    if date < node.0 {
      let previous_date = if index == 0 {
        self.reference_date
      } else {
        self.nodes[index - 1].0
      }
      let previous_factor = if index == 0 {
        1.0
      } else {
        self.nodes[index - 1].1
      }
      let total = previous_date.days_until(node.0).to_double()
      let elapsed = previous_date.days_until(date).to_double()
      return Ok(previous_factor + (node.1 - previous_factor) * elapsed / total)
    }
  }
  Err(@types.InvalidSchedule)
}
