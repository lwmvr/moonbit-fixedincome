///|
test "cash ledger tracks closing and category balances" {
  let start = @types.Date::new(2025, 1, 1).unwrap()
  let ledger = CashLedger::new(100.0).unwrap()
  let ledger = ledger
    .record(LedgerEntry::new(start, 20.0, "interest", "coupon").unwrap())
    .unwrap()
  let ledger = ledger
    .record(
      LedgerEntry::new(start.add_days(1), -5.0, "fee", "service").unwrap(),
    )
    .unwrap()
  assert_true(ledger.closing_balance() == 115.0)
  assert_true(ledger.category_total("interest") == 20.0)
}

///|
test "cash ledger rejects entries that move backwards" {
  let date = @types.Date::new(2025, 1, 2).unwrap()
  let earlier = @types.Date::new(2025, 1, 1).unwrap()
  let ledger = CashLedger::new(0.0)
    .unwrap()
    .record(LedgerEntry::new(date, 1.0, "a", "a").unwrap())
    .unwrap()
  match ledger.record(LedgerEntry::new(earlier, 1.0, "b", "b").unwrap()) {
    Ok(_) => fail("ledger must remain ordered")
    Err(_) => ()
  }
}
