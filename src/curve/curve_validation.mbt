///|
pub fn validate_curve_nodes(
  reference_date : @types.Date,
  nodes : Array[(@types.Date, Double)],
) -> Result[Int, @types.DomainError] {
  if nodes.length() == 0 {
    return Err(@types.InvalidSchedule)
  }
  let mut previous_date = reference_date
  let mut previous_factor = 1.0
  for node in nodes {
    if node.0 <= previous_date ||
      node.1 <= 0.0 ||
      node.1.is_nan() ||
      node.1.is_inf() {
      return Err(@types.InvalidSchedule)
    }
    if node.1 > previous_factor {
      return Err(@types.InvalidSchedule)
    }
    previous_date = node.0
    previous_factor = node.1
  }
  Ok(nodes.length())
}

///|
pub fn curve_node_years(
  reference_date : @types.Date,
  node : (@types.Date, Double),
) -> Double {
  reference_date.days_until(node.0).to_double() / 365.0
}
