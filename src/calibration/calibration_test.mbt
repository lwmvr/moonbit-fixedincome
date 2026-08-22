///|
test "piecewise calibration retains supplied discount factors" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  let maturity = @types.Date::new(2026, 1, 1).unwrap()
  let result = calibrate_piecewise(reference, [
    CalibrationPoint::new(maturity, 0.95).unwrap(),
  ]).unwrap()
  assert_eq(result.point_count, 1)
  assert_true(calibration_error(result) > 0.04)
  assert_true(result.curve.discount_factor(maturity).unwrap() == 0.95)
}

///|
test "calibration rejects nonmonotone points" {
  let reference = @types.Date::new(2025, 1, 1).unwrap()
  match
    calibrate_piecewise(reference, [
      CalibrationPoint::new(@types.Date::new(2026, 1, 1).unwrap(), 0.95).unwrap(),
      CalibrationPoint::new(@types.Date::new(2027, 1, 1).unwrap(), 0.96).unwrap(),
    ]) {
    Ok(_) => fail("factors must decrease")
    Err(_) => ()
  }
}
