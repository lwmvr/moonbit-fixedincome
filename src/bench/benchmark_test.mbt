///|
test "benchmark profile contains a reproducible portfolio" {
  let result = run_benchmark().unwrap()
  assert_eq(result.instrument_count, 12)
  assert_true(result.cash_flow_count > result.instrument_count)
  assert_true(result.present_value > 10000.0)
}

///|
fn assert_true(value : Bool) -> Unit raise Error {
  assert_eq(value, true)
}
