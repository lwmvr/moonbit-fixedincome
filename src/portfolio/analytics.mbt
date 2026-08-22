///|
pub(all) struct PortfolioExposure {
  holding_count : Int
  cash_flow_count : Int
  positive_amount : Double
  negative_amount : Double
  net_amount : Double
} derive(@debug.Debug)

///|
pub fn exposure(book : PortfolioBook) -> PortfolioExposure {
  let mut count = 0
  let mut positive = 0.0
  let mut negative = 0.0
  for holding in book.holdings() {
    for flow in holding.cash_flows() {
      count = count + 1
      if flow.amount >= 0.0 {
        positive = positive + flow.amount * holding.quantity
      } else {
        negative = negative + flow.amount * holding.quantity
      }
    }
  }
  {
    holding_count: book.count(),
    cash_flow_count: count,
    positive_amount: positive,
    negative_amount: negative,
    net_amount: positive + negative,
  }
}

///|
pub fn exposure_by_date(book : PortfolioBook, date : @types.Date) -> Double {
  let mut total = 0.0
  for holding in book.holdings() {
    for flow in holding.cash_flows() {
      if flow.payment_date == date {
        total = total + flow.amount * holding.quantity
      }
    }
  }
  total
}

///|
pub fn exposure_by_kind(
  book : PortfolioBook,
  kind : @cashflow.CashFlowKind,
) -> Double {
  let mut total = 0.0
  for holding in book.holdings() {
    for flow in holding.cash_flows() {
      if flow.kind == kind {
        total = total + flow.amount * holding.quantity
      }
    }
  }
  total
}

///|
pub fn portfolio_cash_flow_count(book : PortfolioBook) -> Int {
  let mut count = 0
  for holding in book.holdings() {
    count = count + holding.cash_flows().length()
  }
  count
}

///|
pub fn portfolio_net_income(
  book : PortfolioBook,
  start : @types.Date,
  end : @types.Date,
) -> Double {
  let mut total = 0.0
  for holding in book.holdings() {
    for flow in holding.cash_flows() {
      if flow.payment_date >= start && flow.payment_date <= end {
        total = total + flow.amount * holding.quantity
      }
    }
  }
  total
}

///|
pub fn portfolio_has_negative_exposure(book : PortfolioBook) -> Bool {
  exposure(book).negative_amount < 0.0
}
