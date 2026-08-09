///|
pub(all) enum CashFlowKind {
  Interest
  Principal
  Prepayment
  Fee
} derive(Eq, @debug.Debug)

///|
pub(all) struct CashFlow {
  payment_date : @types.Date
  amount : Double
  kind : CashFlowKind
  label : String
} derive(@debug.Debug)

///|
pub fn CashFlow::new(
  payment_date : @types.Date,
  amount : Double,
  kind : CashFlowKind,
  label : String,
) -> Result[CashFlow, @types.DomainError] {
  if amount.is_nan() || amount.is_inf() {
    return Err(@types.InvalidMoney)
  }
  Ok({ payment_date, amount, kind, label })
}

///|
pub fn fixed_coupon_cash_flows(
  schedule : Array[@calendar.SchedulePeriod],
  notional : Double,
  annual_coupon : Double,
) -> Result[Array[CashFlow], @types.DomainError] {
  if notional <= 0.0 || annual_coupon < 0.0 {
    return Err(@types.InvalidMoney)
  }
  let flows = []
  for period in schedule {
    flows.push(
      CashFlow::new(
        period.payment_date,
        notional * annual_coupon * period.year_fraction,
        Interest,
        "coupon",
      ).unwrap(),
    )
  }
  if schedule.length() > 0 {
    let last = schedule[schedule.length() - 1]
    flows.push(
      CashFlow::new(last.payment_date, notional, Principal, "maturity").unwrap(),
    )
  }
  Ok(flows)
}
