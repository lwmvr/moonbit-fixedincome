///|
pub struct Money {
  currency : String
  minor_units : Int64
  scale : Int
} derive(Eq, @debug.Debug)

///|
pub fn Money::new(
  currency : String,
  minor_units : Int64,
  scale : Int,
) -> Result[Money, DomainError] {
  if currency.is_empty() || scale < 0 || scale > 9 {
    return Err(InvalidMoney)
  }
  Ok({ currency, minor_units, scale })
}

///|
pub fn Money::currency(self : Money) -> String {
  self.currency
}

///|
pub fn Money::minor_units(self : Money) -> Int64 {
  self.minor_units
}

///|
pub fn Money::scale(self : Money) -> Int {
  self.scale
}

///|
pub fn Money::checked_add(
  self : Money,
  other : Money,
) -> Result[Money, DomainError] {
  if self.currency != other.currency || self.scale != other.scale {
    return Err(CurrencyMismatch)
  }
  Ok({
    currency: self.currency,
    minor_units: self.minor_units + other.minor_units,
    scale: self.scale,
  })
}
