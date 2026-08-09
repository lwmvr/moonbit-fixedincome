///|
/// A floating-rate note whose coupon is projected from one reference rate.
pub(all) struct FloatingRateNote {
  start : @types.Date
  maturity : @types.Date
  notional : Double
  spread : Double
  frequency : @calendar.Frequency
  day_count : @calendar.DayCount
  calendar : @calendar.HolidayCalendar
  convention : @calendar.BusinessDayConvention
} derive(@debug.Debug)

///|
pub fn FloatingRateNote::new(
  start : @types.Date,
  maturity : @types.Date,
  notional : Double,
  spread : Double,
  frequency : @calendar.Frequency,
  day_count : @calendar.DayCount,
  calendar : @calendar.HolidayCalendar,
  convention : @calendar.BusinessDayConvention,
) -> Result[FloatingRateNote, @types.DomainError] {
  if notional <= 0.0 || spread < 0.0 || maturity <= start {
    return Err(@types.InvalidMoney)
  }
  Ok({
    start,
    maturity,
    notional,
    spread,
    frequency,
    day_count,
    calendar,
    convention,
  })
}

///|
/// Project the note using a flat reference rate for every accrual period.
pub fn FloatingRateNote::cash_flows(
  self : FloatingRateNote,
  reference_rate : Double,
) -> Result[Array[@cashflow.CashFlow], @types.DomainError] {
  if reference_rate < 0.0 || reference_rate.is_nan() || reference_rate.is_inf() {
    return Err(@types.NonFiniteRate)
  }
  match
    @calendar.generate_schedule(
      self.start,
      self.maturity,
      self.frequency,
      self.day_count,
      self.calendar,
      self.convention,
    ) {
    Err(error) => Err(error)
    Ok(schedule) => {
      let flows = []
      let coupon_rate = reference_rate + self.spread
      for period in schedule {
        flows.push(
          @cashflow.CashFlow::new(
            period.payment_date,
            self.notional * coupon_rate * period.year_fraction,
            @cashflow.Interest,
            "floating coupon",
          ).unwrap(),
        )
      }
      if schedule.length() > 0 {
        let last = schedule[schedule.length() - 1]
        flows.push(
          @cashflow.CashFlow::new(
            last.payment_date,
            self.notional,
            @cashflow.Principal,
            "maturity",
          ).unwrap(),
        )
      }
      Ok(flows)
    }
  }
}

///|
/// A contractual call exercise attached to a fixed-rate bond.
pub(all) struct CallExercise {
  date : @types.Date
  price : Double
} derive(@debug.Debug)

///|
pub(all) struct CallableBond {
  underlying : FixedRateBond
  exercises : Array[CallExercise]
} derive(@debug.Debug)

///|
pub fn CallableBond::new(
  underlying : FixedRateBond,
  exercises : Array[CallExercise],
) -> Result[CallableBond, @types.DomainError] {
  let mut previous = underlying.start
  for exercise in exercises {
    if exercise.date <= previous ||
      exercise.date >= underlying.maturity ||
      exercise.price <= 0.0 ||
      exercise.price.is_nan() ||
      exercise.price.is_inf() {
      return Err(@types.InvalidSchedule)
    }
    previous = exercise.date
  }
  Ok({ underlying, exercises })
}

///|
pub fn CallableBond::first_call(self : CallableBond) -> CallExercise? {
  if self.exercises.length() == 0 {
    None
  } else {
    Some(self.exercises[0])
  }
}

///|
/// Return the contractual exercise price for an exact call date.
pub fn CallableBond::call_price(
  self : CallableBond,
  date : @types.Date,
) -> Result[Double, @types.DomainError] {
  for exercise in self.exercises {
    if exercise.date == date {
      return Ok(exercise.price)
    }
  }
  Err(@types.InvalidSchedule)
}

///|
/// A probability-weighted set of alternative future cash-flow nodes.
pub(all) struct CashFlowTreeNode {
  date : @types.Date
  amount : Double
  probability : Double
  label : String
} derive(@debug.Debug)

///|
pub(all) struct CashFlowTree {
  nodes : Array[CashFlowTreeNode]
} derive(@debug.Debug)

///|
pub fn CashFlowTree::new(
  nodes : Array[CashFlowTreeNode],
) -> Result[CashFlowTree, @types.DomainError] {
  if nodes.length() == 0 {
    return Err(@types.InvalidSchedule)
  }
  let mut probability = 0.0
  for node in nodes {
    if node.amount.is_nan() ||
      node.amount.is_inf() ||
      node.probability < 0.0 ||
      node.probability > 1.0 ||
      node.probability.is_nan() ||
      node.probability.is_inf() {
      return Err(@types.InvalidMoney)
    }
    probability = probability + node.probability
  }
  if !Double::is_close(
      probability,
      1.0,
      absolute_tolerance=0.000001,
      relative_tolerance=0.000001,
    ) {
    return Err(@types.InvalidSchedule)
  }
  Ok({ nodes, })
}

///|
pub fn CashFlowTree::expected_amount(self : CashFlowTree) -> Double {
  let mut total = 0.0
  for node in self.nodes {
    total = total + node.amount * node.probability
  }
  total
}

///|
/// Convert tree nodes into probability-weighted cash flows for downstream pricing.
pub fn CashFlowTree::materialize(
  self : CashFlowTree,
) -> Result[Array[@cashflow.CashFlow], @types.DomainError] {
  let flows = []
  for node in self.nodes {
    flows.push(
      @cashflow.CashFlow::new(
        node.date,
        node.amount * node.probability,
        @cashflow.Principal,
        node.label,
      ).unwrap(),
    )
  }
  Ok(flows)
}
