///|
pub(all) struct CalibrationPoint {
  maturity : @types.Date
  discount_factor : Double
} derive(@debug.Debug)

///|
pub fn CalibrationPoint::new(
  maturity : @types.Date,
  discount_factor : Double,
) -> Result[CalibrationPoint, @types.DomainError] {
  if discount_factor <= 0.0 ||
    discount_factor.is_nan() ||
    discount_factor.is_inf() {
    Err(@types.InvalidSchedule)
  } else {
    Ok({ maturity, discount_factor })
  }
}

///|
pub(all) struct CalibrationResult {
  curve : @curve.DiscountCurve
  point_count : Int
  maximum_error : Double
} derive(@debug.Debug)

///|
pub fn calibrate_piecewise(
  reference : @types.Date,
  points : Array[CalibrationPoint],
) -> Result[CalibrationResult, @types.DomainError] {
  if points.length() == 0 {
    return Err(@types.EmptyCashFlowBook)
  }
  let nodes = []
  let mut previous_date = reference
  let mut previous_factor = 1.0
  let mut maximum_error = 0.0
  for point in points {
    if point.maturity <= previous_date ||
      point.discount_factor > previous_factor {
      return Err(@types.InvalidSchedule)
    }
    nodes.push((point.maturity, point.discount_factor))
    maximum_error = Double::max(
      maximum_error,
      (previous_factor - point.discount_factor).abs(),
    )
    previous_date = point.maturity
    previous_factor = point.discount_factor
  }
  match @curve.PiecewiseCurve::new(reference, nodes) {
    Ok(piecewise) =>
      Ok({
        curve: @curve.DiscountCurve::piecewise(piecewise),
        point_count: points.length(),
        maximum_error,
      })
    Err(error) => Err(error)
  }
}

///|
pub fn calibration_error(result : CalibrationResult) -> Double {
  result.maximum_error
}

///|
pub fn calibrated_curve(result : CalibrationResult) -> @curve.DiscountCurve {
  result.curve
}
