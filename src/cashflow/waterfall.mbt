///|
pub(all) enum WaterfallKind {
  SeniorInterest
  SeniorPrincipal
  JuniorInterest
  JuniorPrincipal
  Residual
} derive(Eq, @debug.Debug)

///|
pub(all) struct WaterfallStep {
  kind : WaterfallKind
  priority : Int
  target : Double
} derive(@debug.Debug)

///|
pub fn WaterfallStep::new(
  kind : WaterfallKind,
  priority : Int,
  target : Double,
) -> Result[WaterfallStep, @types.DomainError] {
  if priority < 0 || target < 0.0 || target.is_nan() || target.is_inf() {
    Err(@types.InvalidSchedule)
  } else {
    Ok({ kind, priority, target })
  }
}

///|
pub(all) struct WaterfallAllocation {
  kind : WaterfallKind
  amount : Double
  remaining : Double
} derive(@debug.Debug)

///|
pub fn apply_waterfall(
  available : Double,
  steps : Array[WaterfallStep],
) -> Result[Array[WaterfallAllocation], @types.DomainError] {
  if available < 0.0 || available.is_nan() || available.is_inf() {
    return Err(@types.InvalidMoney)
  }
  let ordered = steps.copy()
  for index in 1..<ordered.length() {
    let mut cursor = index
    while cursor > 0 && ordered[cursor].priority < ordered[cursor - 1].priority {
      let temp = ordered[cursor]
      ordered[cursor] = ordered[cursor - 1]
      ordered[cursor - 1] = temp
      cursor = cursor - 1
    }
  }
  let result = []
  let mut remaining = available
  for step in ordered {
    let amount = Double::min(step.target, remaining)
    remaining = remaining - amount
    result.push({ kind: step.kind, amount, remaining })
  }
  Ok(result)
}

///|
pub fn waterfall_allocated(allocations : Array[WaterfallAllocation]) -> Double {
  let mut total = 0.0
  for allocation in allocations {
    total = total + allocation.amount
  }
  total
}

///|
pub fn waterfall_remaining(
  allocations : Array[WaterfallAllocation],
  available : Double,
) -> Double {
  if allocations.length() == 0 {
    available
  } else {
    allocations[allocations.length() - 1].remaining
  }
}

///|
pub fn waterfall_is_priority_ordered(
  allocations : Array[WaterfallAllocation],
) -> Bool {
  if allocations.length() < 2 {
    true
  } else {
    let mut ordered = true
    for index in 1..<allocations.length() {
      if allocations[index].remaining > allocations[index - 1].remaining {
        ordered = false
      }
    }
    ordered
  }
}
