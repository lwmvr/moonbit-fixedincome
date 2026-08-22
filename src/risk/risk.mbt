///|
pub(all) enum RiskError {
  InvalidRiskLimit
  DuplicateRiskFactor
  UnknownRiskFactor
  InvalidExposure
} derive(Eq, @debug.Debug)

///|
pub(all) struct RiskLimit {
  factor : String
  limit : Double
} derive(@debug.Debug)

///|
pub fn RiskLimit::new(
  factor : String,
  limit : Double,
) -> Result[RiskLimit, RiskError] {
  if factor.is_empty() || limit <= 0.0 || limit.is_nan() || limit.is_inf() {
    Err(InvalidRiskLimit)
  } else {
    Ok({ factor, limit })
  }
}

///|
pub fn RiskLimit::factor(self : RiskLimit) -> String {
  self.factor
}

///|
pub fn RiskLimit::limit(self : RiskLimit) -> Double {
  self.limit
}

///|
pub(all) struct RiskExposure {
  factor : String
  signed : Double
} derive(@debug.Debug)

///|
pub fn RiskExposure::new(
  factor : String,
  signed : Double,
) -> Result[RiskExposure, RiskError] {
  if factor.is_empty() || signed.is_nan() || signed.is_inf() {
    Err(InvalidExposure)
  } else {
    Ok({ factor, signed })
  }
}

///|
pub fn RiskExposure::factor(self : RiskExposure) -> String {
  self.factor
}

///|
pub fn RiskExposure::signed(self : RiskExposure) -> Double {
  self.signed
}

///|
pub(all) struct RiskBook {
  limits : Array[RiskLimit]
  exposures : Array[RiskExposure]
} derive(@debug.Debug)

///|
pub fn RiskBook::new(limits : Array[RiskLimit]) -> Result[RiskBook, RiskError] {
  if limits.length() == 0 {
    return Err(InvalidRiskLimit)
  }
  for index in 0..<limits.length() {
    for previous in 0..<index {
      if limits[previous].factor == limits[index].factor {
        return Err(DuplicateRiskFactor)
      }
    }
  }
  Ok({ limits, exposures: [] })
}

///|
pub fn RiskBook::count(self : RiskBook) -> Int {
  self.limits.length()
}

///|
fn RiskBook::find_limit(self : RiskBook, factor : String) -> RiskLimit? {
  for limit in self.limits {
    if limit.factor == factor {
      return Some(limit)
    }
  }
  None
}

///|
fn RiskBook::find_exposure(self : RiskBook, factor : String) -> Int? {
  for index in 0..<self.exposures.length() {
    if self.exposures[index].factor == factor {
      return Some(index)
    }
  }
  None
}

///|
pub fn RiskBook::record(
  self : RiskBook,
  factor : String,
  amount : Double,
) -> Result[Unit, RiskError] {
  let limit = match self.find_limit(factor) {
    Some(value) => value
    None => return Err(UnknownRiskFactor)
  }
  if amount.is_nan() || amount.is_inf() || limit.limit <= 0.0 {
    return Err(InvalidExposure)
  }
  match self.find_exposure(factor) {
    Some(index) =>
      self.exposures[index] = {
        factor,
        signed: self.exposures[index].signed + amount,
      }
    None => self.exposures.push({ factor, signed: amount })
  }
  Ok(())
}

///|
pub fn RiskBook::exposure(self : RiskBook, factor : String) -> Double {
  match self.find_exposure(factor) {
    Some(index) => self.exposures[index].signed
    None => 0.0
  }
}

///|
pub fn RiskBook::absolute_exposure(self : RiskBook, factor : String) -> Double {
  self.exposure(factor).abs()
}

///|
pub fn RiskBook::utilization(self : RiskBook, factor : String) -> Double {
  match self.find_limit(factor) {
    Some(limit) => self.absolute_exposure(factor) / limit.limit
    None => 0.0
  }
}

///|
pub fn RiskBook::is_within(
  self : RiskBook,
  factor : String,
  additional : Double,
) -> Bool {
  match self.find_limit(factor) {
    Some(limit) => (self.exposure(factor) + additional).abs() <= limit.limit
    None => false
  }
}

///|
pub fn RiskBook::headroom(self : RiskBook, factor : String) -> Double {
  match self.find_limit(factor) {
    Some(limit) =>
      Double::max(0.0, limit.limit - self.absolute_exposure(factor))
    None => 0.0
  }
}

///|
pub fn RiskBook::breached(self : RiskBook, factor : String) -> Bool {
  !self.is_within(factor, 0.0)
}

///|
pub fn RiskBook::factors(self : RiskBook) -> Array[String] {
  let result = []
  for limit in self.limits {
    result.push(limit.factor)
  }
  result
}

///|
pub fn RiskBook::limits(self : RiskBook) -> Array[Double] {
  let result = []
  for limit in self.limits {
    result.push(limit.limit)
  }
  result
}
