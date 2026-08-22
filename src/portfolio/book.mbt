///|
pub(all) struct Holding {
  label : String
  quantity : Double
  cash_flows : Array[@cashflow.CashFlow]
} derive(@debug.Debug)

///|
pub fn Holding::new(
  label : String,
  quantity : Double,
  cash_flows : Array[@cashflow.CashFlow],
) -> Holding {
  { label, quantity, cash_flows }
}

///|
pub fn Holding::label(self : Holding) -> String {
  self.label
}

///|
pub fn Holding::quantity(self : Holding) -> Double {
  self.quantity
}

///|
pub fn Holding::cash_flows(self : Holding) -> Array[@cashflow.CashFlow] {
  self.cash_flows
}

///|
pub(all) struct PortfolioBook {
  holdings : Array[Holding]
} derive(@debug.Debug)

///|
pub fn PortfolioBook::new(
  holdings : Array[Holding],
) -> Result[PortfolioBook, @types.DomainError] {
  for index in 0..<holdings.length() {
    let holding = holdings[index]
    if holding.label.is_empty() ||
      holding.quantity <= 0.0 ||
      holding.quantity.is_nan() ||
      holding.quantity.is_inf() {
      return Err(@types.InvalidMoney)
    }
    for previous in 0..<index {
      if holdings[previous].label == holding.label {
        return Err(@types.InvalidSchedule)
      }
    }
  }
  Ok({ holdings, })
}

///|
pub fn PortfolioBook::holdings(self : PortfolioBook) -> Array[Holding] {
  self.holdings
}

///|
pub fn PortfolioBook::count(self : PortfolioBook) -> Int {
  self.holdings.length()
}

///|
pub fn PortfolioBook::total_quantity(self : PortfolioBook) -> Double {
  let mut total = 0.0
  for holding in self.holdings {
    total = total + holding.quantity
  }
  total
}

///|
pub fn PortfolioBook::aggregate_cash_flows(
  self : PortfolioBook,
) -> Result[Array[@cashflow.CashFlow], @types.DomainError] {
  let flows = []
  for holding in self.holdings {
    match @cashflow.scale_cash_flows(holding.cash_flows, holding.quantity) {
      Ok(values) =>
        for value in values {
          flows.push(value)
        }
      Err(error) => return Err(error)
    }
  }
  @cashflow.merge_cash_flows(flows)
}

///|
pub fn PortfolioBook::present_value(
  self : PortfolioBook,
  curve : @curve.DiscountCurve,
) -> Result[Double, @types.DomainError] {
  match self.aggregate_cash_flows() {
    Err(error) => Err(error)
    Ok(flows) =>
      match @pricing.present_value(flows, curve) {
        Ok(value) => Ok(value.value)
        Err(error) => Err(error)
      }
  }
}

///|
pub fn PortfolioBook::position_value(
  self : PortfolioBook,
  index : Int,
  curve : @curve.DiscountCurve,
) -> Result[Double, @types.DomainError] {
  if index < 0 || index >= self.holdings.length() {
    return Err(@types.InvalidSchedule)
  }
  let holding = self.holdings[index]
  match @pricing.present_value(holding.cash_flows, curve) {
    Ok(value) => Ok(value.value * holding.quantity)
    Err(error) => Err(error)
  }
}

///|
pub fn PortfolioBook::weights(self : PortfolioBook) -> Array[Double] {
  let total = self.total_quantity()
  let result = []
  for holding in self.holdings {
    result.push(if total == 0.0 { 0.0 } else { holding.quantity / total })
  }
  result
}

///|
pub fn PortfolioBook::labels(self : PortfolioBook) -> Array[String] {
  let result = []
  for holding in self.holdings {
    result.push(holding.label)
  }
  result
}
