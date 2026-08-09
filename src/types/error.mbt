///|
pub enum DomainError {
  InvalidDate
  InvalidMoney
  CurrencyMismatch
  NonFiniteRate
} derive(Eq, @debug.Debug)
