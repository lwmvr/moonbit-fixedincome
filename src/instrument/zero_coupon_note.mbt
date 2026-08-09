///|
pub(all) struct ZeroCouponNote {
  start : @types.Date
  maturity : @types.Date
  notional : Double
} derive(@debug.Debug)

///|
pub fn ZeroCouponNote::new(
  start : @types.Date,
  maturity : @types.Date,
  notional : Double,
) -> Result[ZeroCouponNote, @types.DomainError] {
  if notional <= 0.0 || maturity <= start {
    return Err(@types.InvalidMoney)
  }
  Ok({ start, maturity, notional })
}

///|
pub fn ZeroCouponNote::cash_flows(
  self : ZeroCouponNote,
) -> Result[Array[@cashflow.CashFlow], @types.DomainError] {
  Ok([
    @cashflow.CashFlow::new(
      self.maturity,
      self.notional,
      @cashflow.Principal,
      "maturity",
    ).unwrap(),
  ])
}
