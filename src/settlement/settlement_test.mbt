///|
test "settlement batch rejects empty legs" {
  let result = SettlementBatch::new([])
  inspect(
    match result {
      Err(EmptySettlement) => true
      _ => false
    },
    content="true",
  )
}

///|
test "settlement instruction settles on or after value date" {
  let value_date = @types.Date::new(2026, 1, 5).unwrap()
  let leg = SettlementLeg::new("bond-1", value_date, 100.0, "USD").unwrap()
  inspect(leg.is_settled(value_date), content="true")
  inspect(leg.is_settled(value_date.add_days(-1)), content="false")
}

///|
test "settlement batch nets same currency" {
  let date = @types.Date::new(2026, 1, 5).unwrap()
  let first = SettlementLeg::new("a", date, 100.0, "USD").unwrap()
  let second = SettlementLeg::new("b", date, -40.0, "USD").unwrap()
  let batch = SettlementBatch::new([first, second]).unwrap()
  inspect(batch.net_amount("USD"), content="60")
}

///|
test "settlement batch reports currencies independently" {
  let date = @types.Date::new(2026, 1, 5).unwrap()
  let usd = SettlementLeg::new("usd", date, 100.0, "USD").unwrap()
  let eur = SettlementLeg::new("eur", date, 75.0, "EUR").unwrap()
  let batch = SettlementBatch::new([usd, eur]).unwrap()
  inspect(batch.net_amount("EUR"), content="75")
  inspect(batch.net_amount("JPY"), content="0")
}

///|
test "settlement status follows date and amount" {
  let date = @types.Date::new(2026, 1, 5).unwrap()
  let leg = SettlementLeg::new("zero", date, 0.0, "USD").unwrap()
  inspect(
    match leg.status(date) {
      Cancelled => true
      _ => false
    },
    content="true",
  )
}

///|
test "settlement rejects invalid amount and currency" {
  let date = @types.Date::new(2026, 1, 5).unwrap()
  inspect(
    match SettlementLeg::new("x", date, @double.not_a_number, "USD") {
      Err(InvalidSettlement) => true
      _ => false
    },
    content="true",
  )
  inspect(
    match SettlementLeg::new("x", date, 1.0, "") {
      Err(InvalidSettlement) => true
      _ => false
    },
    content="true",
  )
}
