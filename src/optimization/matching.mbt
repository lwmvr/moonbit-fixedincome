///|
pub(all) struct MatchingTarget {
  date : @types.Date
  amount : Double
} derive(@debug.Debug)

///|
pub fn MatchingTarget::new(
  date : @types.Date,
  amount : Double,
) -> Result[MatchingTarget, @types.DomainError] {
  if amount < 0.0 || amount.is_nan() || amount.is_inf() {
    Err(@types.InvalidMoney)
  } else {
    Ok({ date, amount })
  }
}

///|
pub(all) struct MatchingAllocation {
  date : @types.Date
  available : Double
  allocated : Double
  residual : Double
} derive(@debug.Debug)

///|
pub fn match_cash_flows(
  sources : Array[@cashflow.CashFlow],
  targets : Array[MatchingTarget],
) -> Result[Array[MatchingAllocation], @types.DomainError] {
  let allocations = []
  for target in targets {
    let mut available = 0.0
    for source in sources {
      if source.payment_date == target.date {
        available = available + source.amount
      }
    }
    let allocated = Double::min(available, target.amount)
    allocations.push({
      date: target.date,
      available,
      allocated,
      residual: target.amount - allocated,
    })
  }
  Ok(allocations)
}

///|
pub fn matching_residual(allocations : Array[MatchingAllocation]) -> Double {
  let mut total = 0.0
  for allocation in allocations {
    total = total + allocation.residual
  }
  total
}

///|
pub fn matching_coverage(allocations : Array[MatchingAllocation]) -> Double {
  let mut target = 0.0
  let mut allocated = 0.0
  for allocation in allocations {
    target = target + allocation.allocated + allocation.residual
    allocated = allocated + allocation.allocated
  }
  if target == 0.0 {
    0.0
  } else {
    allocated / target
  }
}

///|
pub fn matching_is_complete(allocations : Array[MatchingAllocation]) -> Bool {
  matching_residual(allocations).abs() < 0.000001
}
