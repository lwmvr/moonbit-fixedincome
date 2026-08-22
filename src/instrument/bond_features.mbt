///|
pub fn FixedRateBond::coupon_rate(self : FixedRateBond) -> Double {
  self.coupon
}

///|
pub fn FixedRateBond::notional_amount(self : FixedRateBond) -> Double {
  self.notional
}

///|
pub fn FixedRateBond::maturity_date(self : FixedRateBond) -> @types.Date {
  self.maturity
}

///|
pub fn FixedRateBond::cash_flow_count(
  self : FixedRateBond,
) -> Result[Int, @types.DomainError] {
  match self.cash_flows() {
    Ok(flows) => Ok(flows.length())
    Err(error) => Err(error)
  }
}

///|
pub fn FixedRateBond::scaled_cash_flows(
  self : FixedRateBond,
  quantity : Double,
) -> Result[Array[@cashflow.CashFlow], @types.DomainError] {
  match self.cash_flows() {
    Ok(flows) => @cashflow.scale_cash_flows(flows, quantity)
    Err(error) => Err(error)
  }
}

///|
pub fn CallableBond::exercise_dates(self : CallableBond) -> Array[@types.Date] {
  let dates = []
  for exercise in self.exercises {
    dates.push(exercise.date)
  }
  dates
}

///|
pub fn CallExercise::new(date : @types.Date, price : Double) -> CallExercise {
  { date, price }
}

///|
pub fn CallableBond::exercise_count(self : CallableBond) -> Int {
  self.exercises.length()
}

///|
pub fn CallableBond::has_exercise_on(
  self : CallableBond,
  date : @types.Date,
) -> Bool {
  for exercise in self.exercises {
    if exercise.date == date {
      return true
    }
  }
  false
}

///|
pub fn ZeroCouponNote::discounted_cash_flow(
  self : ZeroCouponNote,
  curve : @curve.DiscountCurve,
) -> Result[Double, @types.DomainError] {
  match self.cash_flows() {
    Err(error) => Err(error)
    Ok(flows) =>
      match @pricing.present_value(flows, curve) {
        Ok(value) => Ok(value.value)
        Err(error) => Err(error)
      }
  }
}
