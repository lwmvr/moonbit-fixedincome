///|
pub(all) struct CurveMetric {
  present_value : Double
  duration : Double
  convexity : Double
} derive(@debug.Debug)

///|
pub fn curve_metrics(
  cash_flows : Array[@cashflow.CashFlow],
  reference : @types.Date,
  yield_rate : Double,
) -> Result[CurveMetric, @types.DomainError] {
  let metrics = risk_metrics(cash_flows, reference, yield_rate)
  match metrics {
    Err(error) => Err(error)
    Ok(value) =>
      match price_from_yield(cash_flows, reference, yield_rate) {
        Err(error) => Err(error)
        Ok(price) =>
          Ok({
            present_value: price,
            duration: value.modified_duration,
            convexity: value.convexity,
          })
      }
  }
}

///|
pub fn duration_weighted_value(metrics : Array[CurveMetric]) -> Double {
  let mut total = 0.0
  let mut weighted = 0.0
  for metric in metrics {
    total = total + metric.present_value
    weighted = weighted + metric.present_value * metric.duration
  }
  if total == 0.0 {
    0.0
  } else {
    weighted / total
  }
}

///|
pub fn convexity_weighted_value(metrics : Array[CurveMetric]) -> Double {
  let mut total = 0.0
  let mut weighted = 0.0
  for metric in metrics {
    total = total + metric.present_value
    weighted = weighted + metric.present_value * metric.convexity
  }
  if total == 0.0 {
    0.0
  } else {
    weighted / total
  }
}

///|
pub fn price_change_from_duration(
  price : Double,
  duration : Double,
  convexity : Double,
  yield_change : Double,
) -> Result[Double, @types.DomainError] {
  if price < 0.0 ||
    duration < 0.0 ||
    convexity < 0.0 ||
    yield_change.is_nan() ||
    yield_change.is_inf() {
    return Err(@types.InvalidMoney)
  }
  Ok(
    price *
    (-duration * yield_change + 0.5 * convexity * yield_change * yield_change),
  )
}
