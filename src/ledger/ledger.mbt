///|
pub(all) struct LedgerEntry {
  date : @types.Date
  amount : Double
  category : String
  description : String
} derive(@debug.Debug)

///|
pub fn LedgerEntry::new(
  date : @types.Date,
  amount : Double,
  category : String,
  description : String,
) -> Result[LedgerEntry, @types.DomainError] {
  if amount.is_nan() || amount.is_inf() || category.is_empty() {
    Err(@types.InvalidMoney)
  } else {
    Ok({ date, amount, category, description })
  }
}

///|
pub fn LedgerEntry::date(self : LedgerEntry) -> @types.Date {
  self.date
}

///|
pub fn LedgerEntry::amount(self : LedgerEntry) -> Double {
  self.amount
}

///|
pub fn LedgerEntry::category(self : LedgerEntry) -> String {
  self.category
}

///|
pub(all) struct CashLedger {
  entries : Array[LedgerEntry]
  opening_balance : Double
} derive(@debug.Debug)

///|
pub fn CashLedger::new(
  opening_balance : Double,
) -> Result[CashLedger, @types.DomainError] {
  if opening_balance.is_nan() || opening_balance.is_inf() {
    Err(@types.InvalidMoney)
  } else {
    Ok({ entries: [], opening_balance })
  }
}

///|
pub fn CashLedger::record(
  self : CashLedger,
  entry : LedgerEntry,
) -> Result[CashLedger, @types.DomainError] {
  if self.entries.length() > 0 &&
    entry.date() < self.entries[self.entries.length() - 1].date() {
    return Err(@types.UnsortedCashFlows)
  }
  let entries = self.entries.copy()
  entries.push(entry)
  Ok({ entries, opening_balance: self.opening_balance })
}

///|
pub fn CashLedger::entries(self : CashLedger) -> Array[LedgerEntry] {
  self.entries
}

///|
pub fn CashLedger::closing_balance(self : CashLedger) -> Double {
  let mut balance = self.opening_balance
  for entry in self.entries {
    balance = balance + entry.amount
  }
  balance
}

///|
pub fn CashLedger::balance_at(self : CashLedger, date : @types.Date) -> Double {
  let mut balance = self.opening_balance
  for entry in self.entries {
    if entry.date <= date {
      balance = balance + entry.amount
    }
  }
  balance
}

///|
pub fn CashLedger::category_total(
  self : CashLedger,
  category : String,
) -> Double {
  let mut total = 0.0
  for entry in self.entries {
    if entry.category == category {
      total = total + entry.amount
    }
  }
  total
}

///|
pub fn CashLedger::between(
  self : CashLedger,
  start : @types.Date,
  end : @types.Date,
) -> Array[LedgerEntry] {
  let result = []
  for entry in self.entries {
    if entry.date >= start && entry.date <= end {
      result.push(entry)
    }
  }
  result
}

///|
pub fn CashLedger::is_sorted(self : CashLedger) -> Bool {
  for index in 1..<self.entries.length() {
    if self.entries[index].date < self.entries[index - 1].date {
      return false
    }
  }
  true
}
