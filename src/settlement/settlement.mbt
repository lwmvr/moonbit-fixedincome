///|
pub(all) enum SettlementError {
  EmptySettlement
  InvalidSettlement
  DuplicateReference
} derive(Eq, @debug.Debug)

///|
pub(all) enum SettlementStatus {
  Pending
  Settled
  Cancelled
} derive(Eq, @debug.Debug)

///|
pub(all) struct SettlementLeg {
  reference : String
  value_date : @types.Date
  amount : Double
  currency : String
} derive(@debug.Debug)

///|
pub fn SettlementLeg::new(
  reference : String,
  value_date : @types.Date,
  amount : Double,
  currency : String,
) -> Result[SettlementLeg, SettlementError] {
  if reference.is_empty() ||
    currency.is_empty() ||
    amount.is_nan() ||
    amount.is_inf() {
    return Err(InvalidSettlement)
  }
  Ok({ reference, value_date, amount, currency })
}

///|
pub fn SettlementLeg::reference(self : SettlementLeg) -> String {
  self.reference
}

///|
pub fn SettlementLeg::value_date(self : SettlementLeg) -> @types.Date {
  self.value_date
}

///|
pub fn SettlementLeg::amount(self : SettlementLeg) -> Double {
  self.amount
}

///|
pub fn SettlementLeg::currency(self : SettlementLeg) -> String {
  self.currency
}

///|
pub fn SettlementLeg::is_settled(
  self : SettlementLeg,
  as_of : @types.Date,
) -> Bool {
  self.value_date.days_until(as_of) >= 0
}

///|
pub fn SettlementLeg::status(
  self : SettlementLeg,
  as_of : @types.Date,
) -> SettlementStatus {
  if self.amount == 0.0 {
    Cancelled
  } else if self.is_settled(as_of) {
    Settled
  } else {
    Pending
  }
}

///|
pub fn SettlementLeg::signed_amount(
  self : SettlementLeg,
  direction : Int,
) -> Double {
  if direction < 0 {
    -self.amount
  } else {
    self.amount
  }
}

///|
pub(all) struct SettlementBatch {
  legs : Array[SettlementLeg]
} derive(@debug.Debug)

///|
pub fn SettlementBatch::new(
  legs : Array[SettlementLeg],
) -> Result[SettlementBatch, SettlementError] {
  if legs.length() == 0 {
    return Err(EmptySettlement)
  }
  for index in 0..<legs.length() {
    for previous in 0..<index {
      if legs[previous].reference == legs[index].reference {
        return Err(DuplicateReference)
      }
    }
  }
  Ok({ legs, })
}

///|
pub fn SettlementBatch::legs(self : SettlementBatch) -> Array[SettlementLeg] {
  self.legs
}

///|
pub fn SettlementBatch::count(self : SettlementBatch) -> Int {
  self.legs.length()
}

///|
pub fn SettlementBatch::net_amount(
  self : SettlementBatch,
  currency : String,
) -> Double {
  let mut total = 0.0
  for leg in self.legs {
    if leg.currency == currency {
      total = total + leg.amount
    }
  }
  total
}

///|
pub fn SettlementBatch::gross_amount(
  self : SettlementBatch,
  currency : String,
) -> Double {
  let mut total = 0.0
  for leg in self.legs {
    if leg.currency == currency {
      total = total + leg.amount.abs()
    }
  }
  total
}

///|
pub fn SettlementBatch::currency_count(self : SettlementBatch) -> Int {
  let currencies = []
  for leg in self.legs {
    let mut found = false
    for currency in currencies {
      if currency == leg.currency {
        found = true
      }
    }
    if !found {
      currencies.push(leg.currency)
    }
  }
  currencies.length()
}

///|
pub fn SettlementBatch::pending(
  self : SettlementBatch,
  as_of : @types.Date,
) -> Array[SettlementLeg] {
  let result = []
  for leg in self.legs {
    if leg.status(as_of) == Pending {
      result.push(leg)
    }
  }
  result
}

///|
pub fn SettlementBatch::settled(
  self : SettlementBatch,
  as_of : @types.Date,
) -> Array[SettlementLeg] {
  let result = []
  for leg in self.legs {
    if leg.status(as_of) == Settled {
      result.push(leg)
    }
  }
  result
}

///|
pub fn SettlementBatch::cancelled(
  self : SettlementBatch,
  as_of : @types.Date,
) -> Array[SettlementLeg] {
  let result = []
  for leg in self.legs {
    if leg.status(as_of) == Cancelled {
      result.push(leg)
    }
  }
  result
}

///|
pub fn SettlementBatch::net_by_currency(
  self : SettlementBatch,
  currencies : Array[String],
) -> Array[Double] {
  let result = []
  for currency in currencies {
    result.push(self.net_amount(currency))
  }
  result
}

///|
pub fn SettlementBatch::largest(
  self : SettlementBatch,
  currency : String,
) -> Double {
  let mut largest = 0.0
  for leg in self.legs {
    if leg.currency == currency {
      largest = Double::max(largest, leg.amount.abs())
    }
  }
  largest
}
