///|
pub(all) struct BootstrapNode {
  maturity : @types.Date
  discount_factor : Double
  zero_rate : Double
} derive(@debug.Debug)

///|
pub fn bootstrap_nodes(
  reference : @types.Date,
  quotes : Array[CurveQuote],
) -> Result[Array[BootstrapNode], @types.DomainError] {
  if quotes.length() == 0 {
    return Err(@types.EmptyCashFlowBook)
  }
  let nodes = []
  let mut previous_date = reference
  let mut previous_factor = 1.0
  for quote in quotes {
    let maturity = quote.maturity()
    if maturity <= previous_date {
      return Err(@types.InvalidSchedule)
    }
    match quote.discount_factor(reference) {
      Err(error) => return Err(error)
      Ok(factor) => {
        if factor > previous_factor {
          return Err(@types.InvalidSchedule)
        }
        let years = reference.days_until(maturity).to_double() / 365.0
        nodes.push({
          maturity,
          discount_factor: factor,
          zero_rate: (1.0 / factor - 1.0) / years,
        })
        previous_date = maturity
        previous_factor = factor
      }
    }
  }
  Ok(nodes)
}

///|
pub fn bootstrap_discount_factors(
  nodes : Array[BootstrapNode],
) -> Array[Double] {
  let values = []
  for node in nodes {
    values.push(node.discount_factor)
  }
  values
}

///|
pub fn bootstrap_zero_rates(nodes : Array[BootstrapNode]) -> Array[Double] {
  let values = []
  for node in nodes {
    values.push(node.zero_rate)
  }
  values
}

///|
pub fn bootstrap_average_rate(nodes : Array[BootstrapNode]) -> Double {
  if nodes.length() == 0 {
    0.0
  } else {
    let mut total = 0.0
    for node in nodes {
      total = total + node.zero_rate
    }
    total / nodes.length().to_double()
  }
}
