///|
pub fn Money::checked_sub(
  self : Money,
  other : Money,
) -> Result[Money, DomainError] {
  if self.currency != other.currency || self.scale != other.scale {
    Err(CurrencyMismatch)
  } else {
    Ok({
      currency: self.currency,
      minor_units: self.minor_units - other.minor_units,
      scale: self.scale,
    })
  }
}

///|
pub fn Money::negated(self : Money) -> Money {
  { currency: self.currency, minor_units: -self.minor_units, scale: self.scale }
}

///|
pub fn Money::is_zero(self : Money) -> Bool {
  self.minor_units == 0L
}

///|
pub fn Money::scaled_to(
  self : Money,
  target_scale : Int,
) -> Result[Money, DomainError] {
  if target_scale < 0 || target_scale > 9 {
    return Err(InvalidMoney)
  }
  let mut units = self.minor_units
  if target_scale > self.scale {
    for _ in 0..<(target_scale - self.scale) {
      units = units * 10L
    }
  } else if target_scale < self.scale {
    let divisor = pow10(self.scale - target_scale)
    if units % divisor != 0L {
      return Err(IncompatibleScale)
    }
    units = units / divisor
  }
  Ok({ currency: self.currency, minor_units: units, scale: target_scale })
}

///|
pub fn Money::allocate(
  self : Money,
  parts : Int,
) -> Result[Array[Money], DomainError] {
  if parts <= 0 {
    return Err(InvalidAllocation)
  }
  let result = []
  let base = self.minor_units / parts.to_int64()
  let remainder = self.minor_units % parts.to_int64()
  for index in 0..<parts {
    let extra = if index < remainder.to_int() { 1L } else { 0L }
    result.push({
      currency: self.currency,
      minor_units: base + extra,
      scale: self.scale,
    })
  }
  Ok(result)
}

///|
fn pow10(power : Int) -> Int64 {
  let mut value = 1L
  for _ in 0..<power {
    value = value * 10L
  }
  value
}
