///|
pub(all) struct StressResult {
  base_value : Double
  shocked_value : Double
  absolute_change : Double
  relative_change : Double
} derive(@debug.Debug)

///|
pub fn StressResult::new(
  base_value : Double,
  shocked_value : Double,
) -> StressResult {
  {
    base_value,
    shocked_value,
    absolute_change: shocked_value - base_value,
    relative_change: if base_value == 0.0 {
      0.0
    } else {
      (shocked_value - base_value) / base_value
    },
  }
}
