///|
pub(all) struct KeyRateShift {
  node_index : Int
  shift : Double
} derive(@debug.Debug)

///|
pub fn KeyRateShift::new(
  node_index : Int,
  shift : Double,
) -> Result[KeyRateShift, @types.DomainError] {
  if node_index <= 0 || shift.is_nan() || shift.is_inf() {
    Err(@types.InvalidSchedule)
  } else {
    Ok({ node_index, shift })
  }
}

///|
pub fn KeyRateShift::apply(
  self : KeyRateShift,
  factors : Array[Double],
) -> Array[Double] {
  let result = factors.copy()
  let index = self.node_index - 1
  if index >= 0 && index < result.length() {
    result[index] = Double::max(0.0000000001, result[index] - self.shift)
  }
  result
}

///|
pub fn KeyRateShift::node_index(self : KeyRateShift) -> Int {
  self.node_index
}

///|
pub fn KeyRateShift::shift(self : KeyRateShift) -> Double {
  self.shift
}
