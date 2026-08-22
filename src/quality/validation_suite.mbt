///|
pub fn check_date_order(dates : Array[@types.Date]) -> CheckReport {
  let report = CheckReport::new()
  let mut result = report
  for index in 1..<dates.length() {
    if dates[index] <= dates[index - 1] {
      result = result.add(
        CheckFinding::new("DT001", Error, "dates are not strictly increasing"),
      )
    }
  }
  result
}

///|
pub fn check_amounts(amounts : Array[Double]) -> CheckReport {
  let report = CheckReport::new()
  let mut result = report
  for amount in amounts {
    if amount.is_nan() || amount.is_inf() {
      result = result.add(
        CheckFinding::new("AM001", Error, "amount is not finite"),
      )
    }
    if amount < 0.0 {
      result = result.add(
        CheckFinding::new("AM002", Warning, "amount is negative"),
      )
    }
  }
  result
}

///|
pub fn check_rates(rates : Array[Double]) -> CheckReport {
  let report = CheckReport::new()
  let mut result = report
  for rate in rates {
    if rate.is_nan() || rate.is_inf() {
      result = result.add(
        CheckFinding::new("RT001", Error, "rate is not finite"),
      )
    }
    if rate <= -1.0 {
      result = result.add(
        CheckFinding::new("RT002", Error, "rate is below mathematical domain"),
      )
    }
  }
  result
}

///|
pub fn check_discount_factors(factors : Array[Double]) -> CheckReport {
  let report = CheckReport::new()
  let mut result = report
  let mut previous = 1.0
  for factor in factors {
    if factor <= 0.0 || factor > 1.0 {
      result = result.add(
        CheckFinding::new("DF001", Error, "discount factor outside range"),
      )
    }
    if factor > previous {
      result = result.add(
        CheckFinding::new("DF002", Error, "discount factor increases"),
      )
    }
    previous = factor
  }
  result
}

///|
pub fn check_weights(weights : Array[Double]) -> CheckReport {
  let report = CheckReport::new()
  let mut result = report
  let mut total = 0.0
  for weight in weights {
    if weight < 0.0 || weight.is_nan() || weight.is_inf() {
      result = result.add(
        CheckFinding::new("WT001", Error, "weight is invalid"),
      )
    }
    total = total + weight
  }
  if weights.length() > 0 &&
    !Double::is_close(
      total,
      1.0,
      absolute_tolerance=0.000001,
      relative_tolerance=0.000001,
    ) {
    result = result.add(
      CheckFinding::new("WT002", Warning, "weights do not sum to one"),
    )
  }
  result
}

///|
pub fn check_probability_sum(probabilities : Array[Double]) -> CheckReport {
  let report = CheckReport::new()
  let mut result = report
  let mut total = 0.0
  for probability in probabilities {
    if probability < 0.0 || probability > 1.0 {
      result = result.add(
        CheckFinding::new("PR001", Error, "probability outside range"),
      )
    }
    total = total + probability
  }
  if probabilities.length() > 0 &&
    !Double::is_close(
      total,
      1.0,
      absolute_tolerance=0.000001,
      relative_tolerance=0.000001,
    ) {
    result = result.add(
      CheckFinding::new("PR002", Error, "probabilities do not sum to one"),
    )
  }
  result
}

///|
pub fn run_basic_suite(
  dates : Array[@types.Date],
  amounts : Array[Double],
  rates : Array[Double],
  factors : Array[Double],
) -> CheckReport {
  combine_reports([
    check_date_order(dates),
    check_amounts(amounts),
    check_rates(rates),
    check_discount_factors(factors),
  ])
}
