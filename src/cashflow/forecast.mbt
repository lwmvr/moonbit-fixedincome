///|
pub(all) struct ForecastPoint {
  date : @types.Date
  opening_balance : Double
  inflow : Double
  outflow : Double
  closing_balance : Double
} derive(@debug.Debug)

///|
pub fn forecast_points(
  opening_balance : Double,
  flows : Array[CashFlow],
) -> Result[Array[ForecastPoint], @types.DomainError] {
  if opening_balance.is_nan() || opening_balance.is_inf() {
    return Err(@types.InvalidMoney)
  }
  let merged = merge_cash_flows(flows)
  match merged {
    Err(error) => Err(error)
    Ok(values) => {
      let points = []
      let mut balance = opening_balance
      for flow in values {
        let inflow = if flow.amount >= 0.0 { flow.amount } else { 0.0 }
        let outflow = if flow.amount < 0.0 { -flow.amount } else { 0.0 }
        let opening = balance
        balance = balance + flow.amount
        points.push({
          date: flow.payment_date,
          opening_balance: opening,
          inflow,
          outflow,
          closing_balance: balance,
        })
      }
      Ok(points)
    }
  }
}

///|
pub fn forecast_peak_balance(points : Array[ForecastPoint]) -> Double {
  let mut peak = 0.0
  for point in points {
    peak = Double::max(peak, point.closing_balance)
  }
  peak
}

///|
pub fn forecast_minimum_balance(points : Array[ForecastPoint]) -> Double {
  if points.length() == 0 {
    0.0
  } else {
    let mut minimum = points[0].closing_balance
    for point in points {
      minimum = Double::min(minimum, point.closing_balance)
    }
    minimum
  }
}

///|
pub fn forecast_negative_count(points : Array[ForecastPoint]) -> Int {
  let mut count = 0
  for point in points {
    if point.closing_balance < 0.0 {
      count = count + 1
    }
  }
  count
}

///|
pub fn forecast_at(
  points : Array[ForecastPoint],
  date : @types.Date,
) -> ForecastPoint? {
  for point in points {
    if point.date == date {
      return Some(point)
    }
  }
  None
}

///|
pub fn forecast_total_inflow(points : Array[ForecastPoint]) -> Double {
  let mut total = 0.0
  for point in points {
    total = total + point.inflow
  }
  total
}

///|
pub fn forecast_total_outflow(points : Array[ForecastPoint]) -> Double {
  let mut total = 0.0
  for point in points {
    total = total + point.outflow
  }
  total
}
