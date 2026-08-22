///|
fn main {
  let result = @bench.run_benchmark().unwrap()
  println("moonbit-fixedincome benchmark")
  println("instruments: \{result.instrument_count}")
  println("cash flows: \{result.cash_flow_count}")
  println("present value: \{result.present_value}")
}
