///|
pub fn cash_flow_total(cash_flows : Array[@cashflow.CashFlow]) -> Double {
  let mut total = 0.0
  for flow in cash_flows {
    total = total + flow.amount
  }
  total
}

///|
pub fn weighted_average_life(
  cash_flows : Array[@cashflow.CashFlow],
  reference_date : @types.Date,
) -> Result[Double, @types.DomainError] {
  let mut principal = 0.0
  let mut weighted = 0.0
  for flow in cash_flows {
    if flow.payment_date <= reference_date || flow.amount < 0.0 {
      continue
    }
    if flow.kind == @cashflow.Principal || flow.kind == @cashflow.Prepayment {
      let years = reference_date.days_until(flow.payment_date).to_double() /
        365.0
      principal = principal + flow.amount
      weighted = weighted + years * flow.amount
    }
  }
  if principal <= 0.0 {
    Err(@types.InvalidMoney)
  } else {
    Ok(weighted / principal)
  }
}

///|
pub fn simple_holding_return(
  purchase_price : Double,
  sale_price : Double,
  income : Double,
) -> Result[Double, @types.DomainError] {
  if purchase_price <= 0.0 ||
    purchase_price.is_nan() ||
    sale_price.is_nan() ||
    income.is_nan() {
    Err(@types.InvalidMoney)
  } else {
    Ok((sale_price + income - purchase_price) / purchase_price)
  }
}

///|
pub fn price_from_yield(
  cash_flows : Array[@cashflow.CashFlow],
  reference_date : @types.Date,
  yield_rate : Double,
) -> Result[Double, @types.DomainError] {
  if yield_rate <= -1.0 || yield_rate.is_nan() || yield_rate.is_inf() {
    return Err(@types.NonFiniteRate)
  }
  let mut value = 0.0
  for flow in cash_flows {
    let years = reference_date.days_until(flow.payment_date).to_double() / 365.0
    let denominator = 1.0 + yield_rate * years
    if years <= 0.0 || denominator <= 0.0 {
      return Err(@types.InvalidSchedule)
    }
    value = value + flow.amount / denominator
  }
  Ok(value)
}

///|
pub fn break_even_yield(
  cash_flows : Array[@cashflow.CashFlow],
  reference_date : @types.Date,
  price : Double,
) -> Result[Double, @types.DomainError] {
  if price <= 0.0 {
    return Err(@types.InvalidMoney)
  }
  let mut low = -0.99
  let mut high = 2.0
  let mut middle = 0.0
  for _ in 0..<96 {
    middle = (low + high) / 2.0
    let value = price_from_yield(cash_flows, reference_date, middle).unwrap()
    if value > price {
      low = middle
    } else {
      high = middle
    }
  }
  Ok(middle)
}

///|
pub fn carry_value(
  cash_flows : Array[@cashflow.CashFlow],
  reference_date : @types.Date,
  horizon : @types.Date,
) -> Result[Double, @types.DomainError] {
  if horizon <= reference_date {
    return Err(@types.InvalidSchedule)
  }
  let mut value = 0.0
  for flow in cash_flows {
    if flow.payment_date > reference_date && flow.payment_date <= horizon {
      value = value + flow.amount
    }
  }
  Ok(value)
}
