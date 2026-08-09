///|
pub(all) struct Prepayment {
  date : @types.Date
  amount : Double
} derive(@debug.Debug)

///|
pub fn Prepayment::new(date : @types.Date, amount : Double) -> Prepayment {
  { date, amount }
}

///|
pub(all) struct LoanPayment {
  date : @types.Date
  interest : Double
  principal : Double
  prepayment : Double
  balance : Double
} derive(@debug.Debug)

///|
pub fn equal_principal_schedule(
  schedule : Array[@calendar.SchedulePeriod],
  principal : Double,
  annual_rate : Double,
  prepayments : Array[Prepayment],
) -> Result[Array[LoanPayment], @types.DomainError] {
  if principal <= 0.0 || annual_rate < 0.0 || schedule.length() == 0 {
    return Err(@types.InvalidMoney)
  }
  let base_principal = principal / schedule.length().to_double()
  let payments = []
  let mut balance = principal
  for period in schedule {
    let interest = balance * annual_rate * period.year_fraction
    let requested_prepayment = prepayment_on(prepayments, period.payment_date)
    let principal_payment = Double::min(base_principal, balance)
    let prepayment = Double::min(
      requested_prepayment,
      balance - principal_payment,
    )
    balance = Double::max(0.0, balance - principal_payment - prepayment)
    payments.push({
      date: period.payment_date,
      interest,
      principal: principal_payment,
      prepayment,
      balance,
    })
  }
  Ok(payments)
}

///|
pub fn equal_payment_schedule(
  schedule : Array[@calendar.SchedulePeriod],
  principal : Double,
  annual_rate : Double,
  prepayments : Array[Prepayment],
) -> Result[Array[LoanPayment], @types.DomainError] {
  if principal <= 0.0 || annual_rate < 0.0 || schedule.length() == 0 {
    return Err(@types.InvalidMoney)
  }
  let period_rate = annual_rate * schedule[0].year_fraction
  let factor = pow_one_plus(period_rate, schedule.length())
  let payment = if period_rate == 0.0 {
    principal / schedule.length().to_double()
  } else {
    principal * period_rate * factor / (factor - 1.0)
  }
  let payments = []
  let mut balance = principal
  for period in schedule {
    let interest = balance * annual_rate * period.year_fraction
    let scheduled_principal = Double::min(payment - interest, balance)
    let requested_prepayment = prepayment_on(prepayments, period.payment_date)
    let prepayment = Double::min(
      requested_prepayment,
      balance - scheduled_principal,
    )
    balance = Double::max(0.0, balance - scheduled_principal - prepayment)
    payments.push({
      date: period.payment_date,
      interest,
      principal: scheduled_principal,
      prepayment,
      balance,
    })
  }
  Ok(payments)
}

///|
fn prepayment_on(prepayments : Array[Prepayment], date : @types.Date) -> Double {
  let mut amount = 0.0
  for prepayment in prepayments {
    if prepayment.date == date {
      amount = amount + prepayment.amount
    }
  }
  amount
}

///|
fn pow_one_plus(rate : Double, periods : Int) -> Double {
  let mut result = 1.0
  for _ in 0..<periods {
    result = result * (1.0 + rate)
  }
  result
}
