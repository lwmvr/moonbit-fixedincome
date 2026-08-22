///|
test "loan summary reconciles principal and interest" {
  let date = @types.Date::new(2026, 1, 1).unwrap()
  let payments : Array[LoanPayment] = [
    { date, interest: 5.0, principal: 45.0, prepayment: 0.0, balance: 55.0 },
    {
      date: date.add_months(6),
      interest: 2.0,
      principal: 55.0,
      prepayment: 0.0,
      balance: 0.0,
    },
  ]
  let summary = summarize_loan_payments(payments).unwrap()
  assert_eq(summary.payment_count, 2)
  assert_true(summary.principal_total == 100.0)
  assert_true(interest_share(summary) > 0.06)
}

///|
test "loan summary rejects a balance increase" {
  let date = @types.Date::new(2026, 1, 1).unwrap()
  match
    summarize_loan_payments([
      { date, interest: 1.0, principal: 0.0, prepayment: 0.0, balance: 100.0 },
      {
        date: date.add_months(1),
        interest: 1.0,
        principal: 0.0,
        prepayment: 0.0,
        balance: 101.0,
      },
    ]) {
    Ok(_) => fail("balance must not increase")
    Err(_) => ()
  }
}
