///|
pub fn zero_rate(
  curve : DiscountCurve,
  date : @types.Date,
) -> Result[Double, @types.DomainError] {
  let years = curve.reference_date().days_until(date).to_double() / 365.0
  if years <= 0.0 {
    return Err(@types.InvalidSchedule)
  }
  match curve.discount_factor(date) {
    Ok(factor) => Ok((1.0 / factor - 1.0) / years)
    Err(error) => Err(error)
  }
}

///|
pub fn forward_rate(
  curve : DiscountCurve,
  start : @types.Date,
  end : @types.Date,
) -> Result[Double, @types.DomainError] {
  if end <= start {
    return Err(@types.InvalidSchedule)
  }
  let start_factor = curve.discount_factor(start)
  let end_factor = curve.discount_factor(end)
  match (start_factor, end_factor) {
    (Ok(first), Ok(last)) => {
      let years = start.days_until(end).to_double() / 365.0
      Ok((first / last - 1.0) / years)
    }
    (Err(error), _) => Err(error)
    (_, Err(error)) => Err(error)
  }
}

///|
pub fn discount_factors(
  curve : DiscountCurve,
  dates : Array[@types.Date],
) -> Result[Array[Double], @types.DomainError] {
  let result = []
  for date in dates {
    match curve.discount_factor(date) {
      Ok(value) => result.push(value)
      Err(error) => return Err(error)
    }
  }
  Ok(result)
}

///|
pub fn forward_cash_flow_value(
  amount : Double,
  curve : DiscountCurve,
  start : @types.Date,
  end : @types.Date,
) -> Result[Double, @types.DomainError] {
  if amount < 0.0 {
    return Err(@types.InvalidMoney)
  }
  match forward_rate(curve, start, end) {
    Ok(rate) =>
      Ok(amount * (1.0 + rate * start.days_until(end).to_double() / 365.0))
    Err(error) => Err(error)
  }
}
