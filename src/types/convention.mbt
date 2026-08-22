///|
pub(all) enum Compounding {
  Simple
  Periodic(Int)
} derive(Eq, @debug.Debug)

///|
pub fn Compounding::simple() -> Compounding {
  Simple
}

///|
pub fn Compounding::periodic(
  frequency : Int,
) -> Result[Compounding, DomainError] {
  if frequency <= 0 {
    Err(InvalidCompounding)
  } else {
    Ok(Periodic(frequency))
  }
}

///|
pub fn Compounding::frequency(self : Compounding) -> Int {
  match self {
    Simple => 1
    Periodic(value) => value
  }
}

///|
pub fn Compounding::accumulation_factor(
  self : Compounding,
  annual_rate : Double,
  years : Double,
) -> Double {
  match self {
    Simple => 1.0 + annual_rate * years
    Periodic(frequency) => {
      let base = 1.0 + annual_rate / frequency.to_double()
      if base <= 0.0 {
        0.0
      } else {
        real_power(base, frequency.to_double() * years)
      }
    }
  }
}

///|
pub fn Compounding::discount_factor(
  self : Compounding,
  annual_rate : Double,
  years : Double,
) -> Double {
  let factor = self.accumulation_factor(annual_rate, years)
  if factor == 0.0 {
    0.0
  } else {
    1.0 / factor
  }
}

///|
fn real_power(base : Double, exponent : Double) -> Double {
  if exponent == 0.0 {
    return 1.0
  }
  let integer = exponent.to_int()
  let fraction = exponent - integer.to_double()
  let mut result = 1.0
  if integer >= 0 {
    for _ in 0..<integer {
      result = result * base
    }
  } else {
    for _ in 0..<-integer {
      result = result / base
    }
  }
  result * real_exp(real_log(base) * fraction)
}

///|
fn real_log(value : Double) -> Double {
  let z = (value - 1.0) / (value + 1.0)
  let z2 = z * z
  let mut term = z
  let mut result = 0.0
  for index in 0..<24 {
    result = result + term / (2 * index + 1).to_double()
    term = term * z2
  }
  2.0 * result
}

///|
fn real_exp(value : Double) -> Double {
  let mut term = 1.0
  let mut result = 1.0
  for index in 1..<28 {
    term = term * value / index.to_double()
    result = result + term
  }
  result
}
