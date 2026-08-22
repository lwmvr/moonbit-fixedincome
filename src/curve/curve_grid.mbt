///|
pub(all) struct CurveGrid {
  dates : Array[@types.Date]
  factors : Array[Double]
} derive(@debug.Debug)

///|
pub fn CurveGrid::new(
  dates : Array[@types.Date],
  factors : Array[Double],
) -> Result[CurveGrid, @types.DomainError] {
  if dates.length() == 0 || dates.length() != factors.length() {
    return Err(@types.InvalidSchedule)
  }
  for index in 0..<dates.length() {
    if factors[index] <= 0.0 ||
      factors[index].is_nan() ||
      factors[index].is_inf() {
      return Err(@types.InvalidSchedule)
    }
    if index > 0 &&
      (dates[index] <= dates[index - 1] || factors[index] > factors[index - 1]) {
      return Err(@types.InvalidSchedule)
    }
  }
  Ok({ dates, factors })
}

///|
pub fn CurveGrid::len(self : CurveGrid) -> Int {
  self.dates.length()
}

///|
pub fn CurveGrid::date(
  self : CurveGrid,
  index : Int,
) -> Result[@types.Date, @types.DomainError] {
  if index < 0 || index >= self.dates.length() {
    Err(@types.InvalidSchedule)
  } else {
    Ok(self.dates[index])
  }
}

///|
pub fn CurveGrid::factor(
  self : CurveGrid,
  index : Int,
) -> Result[Double, @types.DomainError] {
  if index < 0 || index >= self.factors.length() {
    Err(@types.InvalidSchedule)
  } else {
    Ok(self.factors[index])
  }
}

///|
pub fn CurveGrid::interpolate(
  self : CurveGrid,
  date : @types.Date,
) -> Result[Double, @types.DomainError] {
  if date < self.dates[0] || date > self.dates[self.dates.length() - 1] {
    return Err(@types.InvalidSchedule)
  }
  for index in 0..<self.dates.length() {
    if date == self.dates[index] {
      return Ok(self.factors[index])
    }
    if date < self.dates[index] {
      let previous_date = if index == 0 {
        return Err(@types.InvalidSchedule)
      } else {
        self.dates[index - 1]
      }
      let total = previous_date.days_until(self.dates[index]).to_double()
      let elapsed = previous_date.days_until(date).to_double()
      return Ok(
        self.factors[index - 1] +
        (self.factors[index] - self.factors[index - 1]) * elapsed / total,
      )
    }
  }
  Err(@types.InvalidSchedule)
}

///|
pub fn CurveGrid::minimum(self : CurveGrid) -> Double {
  let mut value = self.factors[0]
  for factor in self.factors {
    value = Double::min(value, factor)
  }
  value
}

///|
pub fn CurveGrid::maximum(self : CurveGrid) -> Double {
  let mut value = self.factors[0]
  for factor in self.factors {
    value = Double::max(value, factor)
  }
  value
}

///|
pub fn CurveGrid::span(self : CurveGrid) -> Double {
  self.maximum() - self.minimum()
}
