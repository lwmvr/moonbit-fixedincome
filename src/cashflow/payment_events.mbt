///|
pub(all) enum PaymentEvent {
  Interest(@types.Date, Double, String)
  Principal(@types.Date, Double, String)
  Fee(@types.Date, Double, String)
} derive(@debug.Debug)

///|
pub fn PaymentEvent::interest(
  date : @types.Date,
  amount : Double,
  label : String,
) -> PaymentEvent {
  Interest(date, amount, label)
}

///|
pub fn PaymentEvent::principal(
  date : @types.Date,
  amount : Double,
  label : String,
) -> PaymentEvent {
  Principal(date, amount, label)
}

///|
pub fn PaymentEvent::fee(
  date : @types.Date,
  amount : Double,
  label : String,
) -> PaymentEvent {
  Fee(date, amount, label)
}

///|
pub fn expand_payment_events(
  events : Array[PaymentEvent],
) -> Result[Array[CashFlow], @types.DomainError] {
  let flows = []
  let mut previous : @types.Date? = None
  for event in events {
    let date = match event {
      Interest(date, _, _) => date
      Principal(date, _, _) => date
      Fee(date, _, _) => date
    }
    match previous {
      Some(value) => if date < value { return Err(@types.UnsortedCashFlows) }
      None => ()
    }
    let flow = match event {
      Interest(date, amount, label) =>
        CashFlow::new(date, amount, Interest, label)
      Principal(date, amount, label) =>
        CashFlow::new(date, amount, Principal, label)
      Fee(date, amount, label) => CashFlow::new(date, amount, Fee, label)
    }
    match flow {
      Ok(value) => flows.push(value)
      Err(error) => return Err(error)
    }
    previous = Some(date)
  }
  Ok(flows)
}
