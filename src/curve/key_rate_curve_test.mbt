///|
test "key rate shift changes only the selected node" {
  let shift = KeyRateShift::new(2, 0.0001).unwrap()
  let values = shift.apply([0.98, 0.95, 0.91])
  assert_true(values[0] == 0.98 && values[1] < 0.95 && values[2] == 0.91)
}
