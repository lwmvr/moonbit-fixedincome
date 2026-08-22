///|
pub(all) struct CashFlowStatistics {
  count : Int
  total : Double
  interest_total : Double
  principal_total : Double
  weighted_years : Double
} derive(@debug.Debug)

///|
pub fn cash_flow_statistics(
  flows : Array[CashFlow],
  reference : @types.Date,
) -> Result[CashFlowStatistics, @types.DomainError] {
  if flows.length() == 0 {
    return Err(@types.EmptyCashFlowBook)
  }
  let mut total = 0.0
  let mut interest = 0.0
  let mut principal = 0.0
  let mut weighted = 0.0
  for flow in flows {
    if flow.amount.is_nan() ||
      flow.amount.is_inf() ||
      flow.payment_date <= reference {
      return Err(@types.InvalidSchedule)
    }
    let years = reference.days_until(flow.payment_date).to_double() / 365.0
    total = total + flow.amount
    weighted = weighted + years * flow.amount
    match flow.kind {
      Interest => interest = interest + flow.amount
      Principal | Prepayment => principal = principal + flow.amount
      Fee => ()
    }
  }
  Ok({
    count: flows.length(),
    total,
    interest_total: interest,
    principal_total: principal,
    weighted_years: if total == 0.0 {
      0.0
    } else {
      weighted / total
    },
  })
}

///|
pub fn merge_cash_flows(
  flows : Array[CashFlow],
) -> Result[Array[CashFlow], @types.DomainError] {
  let sorted = flows.copy()
  for index in 1..<sorted.length() {
    let mut cursor = index
    while cursor > 0 &&
          sorted[cursor].payment_date < sorted[cursor - 1].payment_date {
      let temp = sorted[cursor]
      sorted[cursor] = sorted[cursor - 1]
      sorted[cursor - 1] = temp
      cursor = cursor - 1
    }
  }
  let merged : Array[CashFlow] = []
  for flow in sorted {
    if merged.length() > 0 {
      let last = merged[merged.length() - 1]
      if last.payment_date == flow.payment_date && last.kind == flow.kind {
        merged[merged.length() - 1] = CashFlow::new(
          last.payment_date,
          last.amount + flow.amount,
          last.kind,
          last.label,
        ).unwrap()
      } else {
        merged.push(flow)
      }
    } else {
      merged.push(flow)
    }
  }
  Ok(merged)
}

///|
pub(all) struct CashFlowLedger {
  entries : Array[CashFlow]
} derive(@debug.Debug)

///|
pub fn CashFlowLedger::empty() -> CashFlowLedger {
  { entries: [] }
}

///|
pub fn CashFlowLedger::record(
  self : CashFlowLedger,
  flow : CashFlow,
) -> CashFlowLedger {
  let entries = self.entries.copy()
  entries.push(flow)
  { entries, }
}

///|
pub fn CashFlowLedger::entries(self : CashFlowLedger) -> Array[CashFlow] {
  self.entries
}

///|
pub fn CashFlowLedger::total(self : CashFlowLedger) -> Double {
  let mut total = 0.0
  for entry in self.entries {
    total = total + entry.amount
  }
  total
}
