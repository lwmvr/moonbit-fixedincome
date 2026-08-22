///|
pub fn count_kind(
  flows : Array[@cashflow.CashFlow],
  kind : @cashflow.CashFlowKind,
) -> Int {
  let mut count = 0
  for flow in flows {
    if flow.kind == kind {
      count = count + 1
    }
  }
  count
}

///|
pub fn sum_kind(
  flows : Array[@cashflow.CashFlow],
  kind : @cashflow.CashFlowKind,
) -> Double {
  let mut total = 0.0
  for flow in flows {
    if flow.kind == kind {
      total = total + flow.amount
    }
  }
  total
}

///|
pub fn sum_positive(flows : Array[@cashflow.CashFlow]) -> Double {
  let mut total = 0.0
  for flow in flows {
    if flow.amount > 0.0 {
      total = total + flow.amount
    }
  }
  total
}

///|
pub fn sum_negative(flows : Array[@cashflow.CashFlow]) -> Double {
  let mut total = 0.0
  for flow in flows {
    if flow.amount < 0.0 {
      total = total + flow.amount
    }
  }
  total
}

///|
pub fn average_amount(flows : Array[@cashflow.CashFlow]) -> Double {
  if flows.length() == 0 {
    0.0
  } else {
    cash_flow_total(flows) / flows.length().to_double()
  }
}

///|
pub fn cash_flow_total(flows : Array[@cashflow.CashFlow]) -> Double {
  let mut total = 0.0
  for flow in flows {
    total = total + flow.amount
  }
  total
}

///|
pub fn maximum_amount(flows : Array[@cashflow.CashFlow]) -> Double {
  if flows.length() == 0 {
    0.0
  } else {
    let mut value = flows[0].amount
    for flow in flows {
      value = Double::max(value, flow.amount)
    }
    value
  }
}

///|
pub fn minimum_amount(flows : Array[@cashflow.CashFlow]) -> Double {
  if flows.length() == 0 {
    0.0
  } else {
    let mut value = flows[0].amount
    for flow in flows {
      value = Double::min(value, flow.amount)
    }
    value
  }
}

///|
pub fn amount_range(flows : Array[@cashflow.CashFlow]) -> Double {
  maximum_amount(flows) - minimum_amount(flows)
}

///|
pub fn amount_variance(flows : Array[@cashflow.CashFlow]) -> Double {
  if flows.length() == 0 {
    0.0
  } else {
    let mean = average_amount(flows)
    let mut total = 0.0
    for flow in flows {
      let difference = flow.amount - mean
      total = total + difference * difference
    }
    total / flows.length().to_double()
  }
}

///|
pub fn date_span_days(flows : Array[@cashflow.CashFlow]) -> Int {
  if flows.length() < 2 {
    0
  } else {
    flows[0].payment_date
    .days_until(flows[flows.length() - 1].payment_date)
    .abs()
  }
}

///|
pub fn first_payment_date(flows : Array[@cashflow.CashFlow]) -> @types.Date? {
  if flows.length() == 0 {
    None
  } else {
    Some(flows[0].payment_date)
  }
}

///|
pub fn last_payment_date(flows : Array[@cashflow.CashFlow]) -> @types.Date? {
  if flows.length() == 0 {
    None
  } else {
    Some(flows[flows.length() - 1].payment_date)
  }
}

///|
pub fn principal_share(flows : Array[@cashflow.CashFlow]) -> Double {
  let total = cash_flow_total(flows)
  if total == 0.0 {
    0.0
  } else {
    sum_kind(flows, @cashflow.Principal) / total
  }
}

///|
pub fn interest_share(flows : Array[@cashflow.CashFlow]) -> Double {
  let total = cash_flow_total(flows)
  if total == 0.0 {
    0.0
  } else {
    sum_kind(flows, @cashflow.Interest) / total
  }
}

///|
pub fn fee_share(flows : Array[@cashflow.CashFlow]) -> Double {
  let total = cash_flow_total(flows)
  if total == 0.0 {
    0.0
  } else {
    sum_kind(flows, @cashflow.Fee) / total
  }
}

///|
pub fn has_principal(flows : Array[@cashflow.CashFlow]) -> Bool {
  count_kind(flows, @cashflow.Principal) > 0
}

///|
pub fn has_interest(flows : Array[@cashflow.CashFlow]) -> Bool {
  count_kind(flows, @cashflow.Interest) > 0
}

///|
pub fn has_fee(flows : Array[@cashflow.CashFlow]) -> Bool {
  count_kind(flows, @cashflow.Fee) > 0
}

///|
pub fn nonzero_flow_count(flows : Array[@cashflow.CashFlow]) -> Int {
  let mut count = 0
  for flow in flows {
    if flow.amount != 0.0 {
      count = count + 1
    }
  }
  count
}

///|
pub fn positive_flow_count(flows : Array[@cashflow.CashFlow]) -> Int {
  let mut count = 0
  for flow in flows {
    if flow.amount > 0.0 {
      count = count + 1
    }
  }
  count
}

///|
pub fn negative_flow_count(flows : Array[@cashflow.CashFlow]) -> Int {
  let mut count = 0
  for flow in flows {
    if flow.amount < 0.0 {
      count = count + 1
    }
  }
  count
}

///|
pub fn cash_flow_density(flows : Array[@cashflow.CashFlow]) -> Double {
  let days = date_span_days(flows)
  if days == 0 {
    flows.length().to_double()
  } else {
    flows.length().to_double() / days.to_double()
  }
}

///|
pub fn amount_abs_total(flows : Array[@cashflow.CashFlow]) -> Double {
  let mut total = 0.0
  for flow in flows {
    total = total + flow.amount.abs()
  }
  total
}

///|
pub fn net_to_gross_ratio(flows : Array[@cashflow.CashFlow]) -> Double {
  let gross = amount_abs_total(flows)
  if gross == 0.0 {
    0.0
  } else {
    cash_flow_total(flows) / gross
  }
}
