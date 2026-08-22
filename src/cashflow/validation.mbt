///|
pub(all) struct CashFlowBook {
  flows : Array[CashFlow]
} derive(@debug.Debug)

///|
pub fn CashFlowBook::new(
  flows : Array[CashFlow],
) -> Result[CashFlowBook, @types.DomainError] {
  if flows.length() == 0 {
    return Err(@types.EmptyCashFlowBook)
  }
  for index in 0..<flows.length() {
    let flow = flows[index]
    if flow.amount.is_nan() || flow.amount.is_inf() {
      return Err(@types.NonFiniteAmount)
    }
    if index > 0 && flows[index - 1].payment_date > flow.payment_date {
      return Err(@types.UnsortedCashFlows)
    }
  }
  Ok({ flows, })
}

///|
pub fn CashFlowBook::len(self : CashFlowBook) -> Int {
  self.flows.length()
}

///|
pub fn CashFlowBook::flows(self : CashFlowBook) -> Array[CashFlow] {
  self.flows
}

///|
pub fn CashFlowBook::total(self : CashFlowBook) -> Double {
  let mut result = 0.0
  for flow in self.flows {
    result = result + flow.amount
  }
  result
}

///|
pub fn CashFlowBook::total_by_kind(
  self : CashFlowBook,
  kind : CashFlowKind,
) -> Double {
  let mut result = 0.0
  for flow in self.flows {
    if flow.kind == kind {
      result = result + flow.amount
    }
  }
  result
}

///|
pub fn CashFlowBook::between(
  self : CashFlowBook,
  start : @types.Date,
  end : @types.Date,
) -> Array[CashFlow] {
  let selected = []
  for flow in self.flows {
    if flow.payment_date >= start && flow.payment_date <= end {
      selected.push(flow)
    }
  }
  selected
}
