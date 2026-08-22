///|
pub(all) struct ProjectionPoint {
  date : @types.Date
  cash_flow_total : Double
  present_value : Double
  cumulative_cash_flow : Double
} derive(@debug.Debug)

///|
pub fn ProjectionPoint::date(self : ProjectionPoint) -> @types.Date {
  self.date
}

///|
pub(all) struct Projection {
  points : Array[ProjectionPoint]
  total_cash_flow : Double
  total_present_value : Double
} derive(@debug.Debug)

///|
pub fn build_projection(
  cash_flows : Array[@cashflow.CashFlow],
  curve : @curve.DiscountCurve,
) -> Result[Projection, @types.DomainError] {
  let merged = @cashflow.merge_cash_flows(cash_flows)
  match merged {
    Err(error) => Err(error)
    Ok(flows) => {
      if flows.length() == 0 {
        return Err(@types.EmptyCashFlowBook)
      }
      let points = []
      let mut cumulative = 0.0
      let mut total_pv = 0.0
      let mut index = 0
      while index < flows.length() {
        let date = flows[index].payment_date
        let mut amount = 0.0
        while index < flows.length() && flows[index].payment_date == date {
          amount = amount + flows[index].amount
          index = index + 1
        }
        cumulative = cumulative + amount
        let factor = curve.discount_factor(date)
        match factor {
          Err(error) => return Err(error)
          Ok(value) => {
            total_pv = total_pv + amount * value
            points.push({
              date,
              cash_flow_total: amount,
              present_value: amount * value,
              cumulative_cash_flow: cumulative,
            })
          }
        }
      }
      Ok({ points, total_cash_flow: cumulative, total_present_value: total_pv })
    }
  }
}

///|
pub fn Projection::points(self : Projection) -> Array[ProjectionPoint] {
  self.points
}

///|
pub fn Projection::cash_flow_total(self : Projection) -> Double {
  self.total_cash_flow
}

///|
pub fn Projection::present_value(self : Projection) -> Double {
  self.total_present_value
}

///|
pub fn Projection::point_at(
  self : Projection,
  date : @types.Date,
) -> ProjectionPoint? {
  for point in self.points {
    if point.date == date {
      return Some(point)
    }
  }
  None
}
