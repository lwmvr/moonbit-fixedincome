///|
pub(all) enum DomainError {
  InvalidDate
  InvalidMoney
  CurrencyMismatch
  NonFiniteRate
  InvalidSchedule
} derive(Eq, @debug.Debug)

///|
pub fn invalid_schedule_error() -> DomainError {
  InvalidSchedule
}
