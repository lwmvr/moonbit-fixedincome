///|
pub(all) enum PrepaymentRule {
  Fixed(Double)
  Percentage(Double)
  None
} derive(@debug.Debug)

///|
pub fn PrepaymentRule::fixed(
  amount : Double,
) -> Result[PrepaymentRule, @types.DomainError] {
  if amount < 0.0 || amount.is_nan() || amount.is_inf() {
    Err(@types.InvalidMoney)
  } else {
    Ok(Fixed(amount))
  }
}

///|
pub fn PrepaymentRule::percentage(
  value : Double,
) -> Result[PrepaymentRule, @types.DomainError] {
  if value < 0.0 || value > 1.0 || value.is_nan() || value.is_inf() {
    Err(@types.InvalidMoney)
  } else {
    Ok(Percentage(value))
  }
}

///|
pub fn PrepaymentRule::none() -> PrepaymentRule {
  None
}

///|
pub fn PrepaymentRule::amount(
  self : PrepaymentRule,
  outstanding : Double,
) -> Result[Double, @types.DomainError] {
  if outstanding < 0.0 || outstanding.is_nan() || outstanding.is_inf() {
    return Err(@types.InvalidMoney)
  }
  match self {
    Fixed(value) => Ok(Double::min(value, outstanding))
    Percentage(value) => Ok(outstanding * value)
    None => Ok(0.0)
  }
}

///|
pub fn PrepaymentRule::remaining_after(
  self : PrepaymentRule,
  outstanding : Double,
) -> Result[Double, @types.DomainError] {
  match self.amount(outstanding) {
    Ok(value) => Ok(outstanding - value)
    Err(error) => Err(error)
  }
}
