///|
pub(all) struct CurveDiagnostics {
  node_count : Int
  first_factor : Double
  last_factor : Double
  minimum_factor : Double
  maximum_factor : Double
  monotone : Bool
} derive(@debug.Debug)

///|
pub fn diagnose_curve(curve : PiecewiseCurve) -> CurveDiagnostics {
  let first = curve.nodes[0].1
  let mut minimum = first
  let mut maximum = first
  let mut monotone = true
  let mut previous = first
  for node in curve.nodes {
    minimum = Double::min(minimum, node.1)
    maximum = Double::max(maximum, node.1)
    if node.1 > previous {
      monotone = false
    }
    previous = node.1
  }
  {
    node_count: curve.nodes.length(),
    first_factor: first,
    last_factor: previous,
    minimum_factor: minimum,
    maximum_factor: maximum,
    monotone,
  }
}

///|
pub fn factor_span(curve : PiecewiseCurve) -> Double {
  curve.nodes[0].1 - curve.nodes[curve.nodes.length() - 1].1
}

///|
pub fn factor_at_node(
  curve : PiecewiseCurve,
  index : Int,
) -> Result[Double, @types.DomainError] {
  if index < 0 || index >= curve.nodes.length() {
    Err(@types.InvalidSchedule)
  } else {
    Ok(curve.nodes[index].1)
  }
}

///|
pub fn node_dates(curve : PiecewiseCurve) -> Array[@types.Date] {
  let dates = []
  for node in curve.nodes {
    dates.push(node.0)
  }
  dates
}
