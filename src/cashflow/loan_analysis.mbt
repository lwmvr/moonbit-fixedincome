///|
pub(all) struct LoanSummary {
  payment_count : Int
  principal_total : Double
  interest_total : Double
  prepayment_total : Double
  final_balance : Double
  peak_interest : Double
} derive(@debug.Debug)

///|
pub fn summarize_loan_payments(
  payments : Array[LoanPayment],
) -> Result[LoanSummary, @types.DomainError] {
  if payments.length() == 0 {
    return Err(@types.EmptyCashFlowBook)
  }
  let mut principal = 0.0
  let mut interest = 0.0
  let mut prepayment = 0.0
  let mut peak = 0.0
  let mut previous_balance = payments[0].balance +
    payments[0].principal +
    payments[0].prepayment
  for payment in payments {
    if payment.interest < 0.0 ||
      payment.principal < 0.0 ||
      payment.prepayment < 0.0 ||
      payment.balance < 0.0 {
      return Err(@types.InvalidMoney)
    }
    if payment.balance > previous_balance + 0.000001 {
      return Err(@types.InvalidSchedule)
    }
    principal = principal + payment.principal
    interest = interest + payment.interest
    prepayment = prepayment + payment.prepayment
    peak = Double::max(peak, payment.interest)
    previous_balance = payment.balance
  }
  Ok({
    payment_count: payments.length(),
    principal_total: principal,
    interest_total: interest,
    prepayment_total: prepayment,
    final_balance: payments[payments.length() - 1].balance,
    peak_interest: peak,
  })
}

///|
pub fn loan_payment_total(payment : LoanPayment) -> Double {
  payment.interest + payment.principal + payment.prepayment
}

///|
pub fn loan_balance_path(payments : Array[LoanPayment]) -> Array[Double] {
  let result = []
  for payment in payments {
    result.push(payment.balance)
  }
  result
}

///|
pub fn payment_at(
  payments : Array[LoanPayment],
  date : @types.Date,
) -> LoanPayment? {
  for payment in payments {
    if payment.date == date {
      return Some(payment)
    }
  }
  None
}

///|
pub fn interest_share(summary : LoanSummary) -> Double {
  let total = summary.principal_total +
    summary.interest_total +
    summary.prepayment_total
  if total == 0.0 {
    0.0
  } else {
    summary.interest_total / total
  }
}

///|
pub fn validate_loan_payments(
  payments : Array[LoanPayment],
) -> Result[Int, @types.DomainError] {
  match summarize_loan_payments(payments) {
    Ok(summary) => Ok(summary.payment_count)
    Err(error) => Err(error)
  }
}
