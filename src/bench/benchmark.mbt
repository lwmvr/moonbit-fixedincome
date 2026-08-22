///|
pub(all) struct BenchmarkResult {
  instrument_count : Int
  cash_flow_count : Int
  present_value : Double
} derive(@debug.Debug)

///|
pub fn run_benchmark() -> Result[BenchmarkResult, @types.DomainError] {
  let reference = @types.Date::new(2025, 1, 2).unwrap()
  let curve = @curve.DiscountCurve::flat(
    @curve.FlatCurve::new(reference, 0.0435).unwrap(),
  )
  let mut total = 0.0
  let mut cash_flow_count = 0
  for index in 0..<12 {
    let maturity = reference.add_months(12 + index % 5 * 6)
    let bond = @instrument.FixedRateBond::new(
      reference,
      maturity,
      1000.0 + index.to_double() * 250.0,
      0.035 + index.to_double() * 0.0005,
      @calendar.SemiAnnual,
      @calendar.Actual365Fixed,
      @calendar.HolidayCalendar::empty(),
      @calendar.Unadjusted,
    )
    match bond {
      Err(error) => return Err(error)
      Ok(value) =>
        match value.cash_flows() {
          Err(error) => return Err(error)
          Ok(flows) =>
            match @pricing.present_value(flows, curve) {
              Err(error) => return Err(error)
              Ok(result) => {
                total = total + result.value
                cash_flow_count = cash_flow_count + flows.length()
              }
            }
        }
    }
  }
  Ok({ instrument_count: 12, cash_flow_count, present_value: total })
}
