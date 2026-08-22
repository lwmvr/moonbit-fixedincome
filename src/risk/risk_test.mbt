///|
test "risk book validates limits" {
  let book = RiskBook::new([RiskLimit::new("rates", 100.0).unwrap()]).unwrap()
  inspect(book.count(), content="1")
  inspect(book.is_within("rates", 80.0), content="true")
  inspect(book.is_within("rates", 120.0), content="false")
}

///|
test "risk book aggregates exposures" {
  let book = RiskBook::new([
    RiskLimit::new("rates", 100.0).unwrap(),
    RiskLimit::new("credit", 50.0).unwrap(),
  ]).unwrap()
  book.record("rates", 40.0).unwrap()
  book.record("rates", -10.0).unwrap()
  book.record("credit", 12.0).unwrap()
  inspect(book.exposure("rates"), content="30")
  inspect(book.utilization("rates"), content="0.3")
}

///|
test "risk book rejects unknown factor" {
  let book = RiskBook::new([RiskLimit::new("rates", 10.0).unwrap()]).unwrap()
  inspect(
    match book.record("unknown", 1.0) {
      Err(UnknownRiskFactor) => true
      _ => false
    },
    content="true",
  )
}

///|
test "risk book handles signed stress" {
  let book = RiskBook::new([RiskLimit::new("rates", 100.0).unwrap()]).unwrap()
  book.record("rates", -60.0).unwrap()
  inspect(book.absolute_exposure("rates"), content="60")
  inspect(book.headroom("rates"), content="40")
}

///|
test "risk book rejects duplicate and invalid limits" {
  inspect(
    match RiskLimit::new("", 1.0) {
      Err(InvalidRiskLimit) => true
      _ => false
    },
    content="true",
  )
  inspect(
    match RiskLimit::new("x", 0.0) {
      Err(InvalidRiskLimit) => true
      _ => false
    },
    content="true",
  )
  let one = RiskLimit::new("x", 1.0).unwrap()
  inspect(
    match RiskBook::new([one, one]) {
      Err(DuplicateRiskFactor) => true
      _ => false
    },
    content="true",
  )
}
