///|
pub(all) struct FloatingRateRule {
  spread : Double
  floor : Double
  cap : Double?
} derive(@debug.Debug)

///|
pub fn FloatingRateRule::new(
  spread : Double,
  floor : Double,
  cap : Double?,
) -> Result[FloatingRateRule, @types.DomainError] {
  if spread.is_nan() || spread.is_inf() || floor.is_nan() || floor.is_inf() {
    return Err(@types.NonFiniteRate)
  }
  match cap {
    Some(value) =>
      if value.is_nan() || value.is_inf() || value < floor {
        Err(@types.InvalidSchedule)
      } else {
        Ok({ spread, floor, cap })
      }
    None => Ok({ spread, floor, cap })
  }
}

///|
pub fn FloatingRateRule::coupon_rate(
  self : FloatingRateRule,
  reference_rate : Double,
) -> Double {
  let raw = reference_rate + self.spread
  let floored = Double::max(raw, self.floor)
  match self.cap {
    Some(value) => Double::min(floored, value)
    None => floored
  }
}

///|
pub fn FloatingRateRule::coupon_amount(
  self : FloatingRateRule,
  reference_rate : Double,
  notional : Double,
  year_fraction : Double,
) -> Result[Double, @types.DomainError] {
  if notional < 0.0 ||
    year_fraction < 0.0 ||
    notional.is_nan() ||
    year_fraction.is_nan() {
    return Err(@types.InvalidMoney)
  }
  Ok(notional * self.coupon_rate(reference_rate) * year_fraction)
}

///|
pub(all) struct ResetObservation {
  fixing_date : @types.Date
  reference_rate : Double
  publication_lag : Int
} derive(@debug.Debug)

///|
pub fn ResetObservation::new(
  fixing_date : @types.Date,
  reference_rate : Double,
  publication_lag : Int,
) -> Result[ResetObservation, @types.DomainError] {
  if reference_rate.is_nan() || reference_rate.is_inf() || publication_lag < 0 {
    return Err(@types.InvalidSchedule)
  }
  Ok({ fixing_date, reference_rate, publication_lag })
}

///|
pub fn ResetObservation::publication_date(
  self : ResetObservation,
) -> @types.Date {
  self.fixing_date.add_days(self.publication_lag)
}
