///|
pub fn finite_values(values : Array[Double]) -> Array[Double] {
  let result = []
  for value in values {
    if !value.is_nan() && !value.is_inf() {
      result.push(value)
    }
  }
  result
}

///|
pub fn arithmetic_mean(values : Array[Double]) -> Double {
  let clean = finite_values(values)
  if clean.length() == 0 {
    0.0
  } else {
    let mut total = 0.0
    for value in clean {
      total = total + value
    }
    total / clean.length().to_double()
  }
}

///|
pub fn geometric_mean(values : Array[Double]) -> Double {
  let clean = finite_values(values)
  if clean.length() == 0 {
    0.0
  } else {
    let mut product = 1.0
    for value in clean {
      if value <= -1.0 {
        return 0.0
      }
      product = product * (1.0 + value)
    }
    @math.pow(product, 1.0 / clean.length().to_double()) - 1.0
  }
}

///|
pub fn variance(values : Array[Double]) -> Double {
  let clean = finite_values(values)
  if clean.length() == 0 {
    0.0
  } else {
    let mean = arithmetic_mean(clean)
    let mut total = 0.0
    for value in clean {
      let gap = value - mean
      total = total + gap * gap
    }
    total / clean.length().to_double()
  }
}

///|
pub fn sample_variance(values : Array[Double]) -> Double {
  let clean = finite_values(values)
  if clean.length() < 2 {
    0.0
  } else {
    let mean = arithmetic_mean(clean)
    let mut total = 0.0
    for value in clean {
      let gap = value - mean
      total = total + gap * gap
    }
    total / (clean.length() - 1).to_double()
  }
}

///|
pub fn volatility(values : Array[Double]) -> Double {
  @math.pow(sample_variance(values), 0.5)
}

///|
pub fn downside_deviation(values : Array[Double], threshold : Double) -> Double {
  let clean = finite_values(values)
  if clean.length() == 0 {
    0.0
  } else {
    let mut total = 0.0
    for value in clean {
      if value < threshold {
        let gap = value - threshold
        total = total + gap * gap
      }
    }
    @math.pow(total / clean.length().to_double(), 0.5)
  }
}

///|
pub fn sharpe_ratio(values : Array[Double], risk_free : Double) -> Double {
  let excess = []
  for value in values {
    if !value.is_nan() && !value.is_inf() {
      excess.push(value - risk_free)
    }
  }
  let deviation = volatility(excess)
  if deviation == 0.0 {
    0.0
  } else {
    arithmetic_mean(excess) / deviation
  }
}

///|
pub fn sortino_ratio(values : Array[Double], target : Double) -> Double {
  let deviation = downside_deviation(values, target)
  if deviation == 0.0 {
    0.0
  } else {
    (arithmetic_mean(values) - target) / deviation
  }
}

///|
pub fn cumulative_return(values : Array[Double]) -> Double {
  let mut result = 1.0
  for value in finite_values(values) {
    result = result * (1.0 + value)
  }
  result - 1.0
}

///|
pub fn cumulative_path(values : Array[Double]) -> Array[Double] {
  let result = []
  let mut level = 1.0
  for value in values {
    level = level * (1.0 + value)
    result.push(level)
  }
  result
}

///|
pub fn maximum_drawdown(values : Array[Double]) -> Double {
  let path = cumulative_path(values)
  if path.length() == 0 {
    0.0
  } else {
    let mut peak = path[0]
    let mut drawdown = 0.0
    for level in path {
      peak = Double::max(peak, level)
      if peak != 0.0 {
        drawdown = Double::max(drawdown, (peak - level) / peak)
      }
    }
    drawdown
  }
}

///|
pub fn recovery_period(values : Array[Double]) -> Int {
  let path = cumulative_path(values)
  if path.length() == 0 {
    0
  } else {
    let mut peak = path[0]
    let mut longest = 0
    let mut current = 0
    for level in path {
      if level >= peak {
        peak = level
        current = 0
      } else {
        current = current + 1
        longest = Int::max(longest, current)
      }
    }
    longest
  }
}

///|
pub fn percentile(values : Array[Double], probability : Double) -> Double {
  let clean = finite_values(values)
  if clean.length() == 0 {
    return 0.0
  }
  clean.sort()
  let bounded = Double::max(0.0, Double::min(1.0, probability))
  let index = (bounded * (clean.length() - 1).to_double()).to_int()
  clean[index]
}

///|
pub fn median(values : Array[Double]) -> Double {
  percentile(values, 0.5)
}

///|
pub fn value_at_risk(values : Array[Double], probability : Double) -> Double {
  -percentile(values, probability)
}

///|
pub fn expected_shortfall(
  values : Array[Double],
  probability : Double,
) -> Double {
  let clean = finite_values(values)
  if clean.length() == 0 {
    0.0
  } else {
    let cutoff = percentile(clean, probability)
    let tail = []
    for value in clean {
      if value <= cutoff {
        tail.push(value)
      }
    }
    -arithmetic_mean(tail)
  }
}

///|
pub fn positive_share(values : Array[Double]) -> Double {
  let clean = finite_values(values)
  if clean.length() == 0 {
    0.0
  } else {
    let mut count = 0
    for value in clean {
      if value > 0.0 {
        count = count + 1
      }
    }
    count.to_double() / clean.length().to_double()
  }
}

///|
pub fn negative_share(values : Array[Double]) -> Double {
  let clean = finite_values(values)
  if clean.length() == 0 {
    0.0
  } else {
    let mut count = 0
    for value in clean {
      if value < 0.0 {
        count = count + 1
      }
    }
    count.to_double() / clean.length().to_double()
  }
}

///|
pub fn best_period(values : Array[Double]) -> Double {
  if values.length() == 0 {
    0.0
  } else {
    let mut result = values[0]
    for value in values {
      result = Double::max(result, value)
    }
    result
  }
}

///|
pub fn worst_period(values : Array[Double]) -> Double {
  if values.length() == 0 {
    0.0
  } else {
    let mut result = values[0]
    for value in values {
      result = Double::min(result, value)
    }
    result
  }
}

///|
pub fn tracking_error(
  values : Array[Double],
  benchmark : Array[Double],
) -> Double {
  let length = Int::min(values.length(), benchmark.length())
  if length < 2 {
    0.0
  } else {
    let differences = []
    for index in 0..<length {
      differences.push(values[index] - benchmark[index])
    }
    volatility(differences)
  }
}

///|
pub fn covariance(values : Array[Double], other : Array[Double]) -> Double {
  let length = Int::min(values.length(), other.length())
  if length < 2 {
    0.0
  } else {
    let left = []
    let right = []
    for index in 0..<length {
      left.push(values[index])
      right.push(other[index])
    }
    let left_mean = arithmetic_mean(left)
    let right_mean = arithmetic_mean(right)
    let mut total = 0.0
    for index in 0..<length {
      total = total + (left[index] - left_mean) * (right[index] - right_mean)
    }
    total / (length - 1).to_double()
  }
}

///|
pub fn correlation(values : Array[Double], other : Array[Double]) -> Double {
  let denominator = volatility(values) * volatility(other)
  if denominator == 0.0 {
    0.0
  } else {
    covariance(values, other) / denominator
  }
}

///|
pub fn beta(values : Array[Double], benchmark : Array[Double]) -> Double {
  let denominator = sample_variance(benchmark)
  if denominator == 0.0 {
    0.0
  } else {
    covariance(values, benchmark) / denominator
  }
}

///|
pub fn annualized_return(
  values : Array[Double],
  periods_per_year : Double,
) -> Double {
  if periods_per_year <= 0.0 || values.length() == 0 {
    0.0
  } else {
    @math.pow(
      1.0 + cumulative_return(values),
      periods_per_year / values.length().to_double(),
    ) -
    1.0
  }
}

///|
pub fn annualized_volatility(
  values : Array[Double],
  periods_per_year : Double,
) -> Double {
  if periods_per_year <= 0.0 {
    0.0
  } else {
    volatility(values) * @math.pow(periods_per_year, 0.5)
  }
}

///|
pub fn gain_total(values : Array[Double]) -> Double {
  let mut result = 0.0
  for value in values {
    if value > 0.0 {
      result = result + value
    }
  }
  result
}

///|
pub fn loss_total(values : Array[Double]) -> Double {
  let mut result = 0.0
  for value in values {
    if value < 0.0 {
      result = result + value.abs()
    }
  }
  result
}

///|
pub fn gain_loss_ratio(values : Array[Double]) -> Double {
  let losses = loss_total(values)
  if losses == 0.0 {
    0.0
  } else {
    gain_total(values) / losses
  }
}

///|
pub fn payoff_ratio(values : Array[Double]) -> Double {
  let gains = []
  let losses = []
  for value in values {
    if value > 0.0 {
      gains.push(value)
    } else if value < 0.0 {
      losses.push(value.abs())
    }
  }
  let average_gain = arithmetic_mean(gains)
  let average_loss = arithmetic_mean(losses)
  if average_loss == 0.0 {
    0.0
  } else {
    average_gain / average_loss
  }
}

///|
pub fn active_returns(
  values : Array[Double],
  benchmark : Array[Double],
) -> Array[Double] {
  let result = []
  let length = Int::min(values.length(), benchmark.length())
  for index in 0..<length {
    result.push(values[index] - benchmark[index])
  }
  result
}

///|
pub fn active_return(
  values : Array[Double],
  benchmark : Array[Double],
) -> Double {
  arithmetic_mean(active_returns(values, benchmark))
}

///|
pub fn information_ratio(
  values : Array[Double],
  benchmark : Array[Double],
) -> Double {
  let active = active_returns(values, benchmark)
  let error = volatility(active)
  if error == 0.0 {
    0.0
  } else {
    arithmetic_mean(active) / error
  }
}

///|
pub fn up_capture(values : Array[Double], benchmark : Array[Double]) -> Double {
  let portfolio = []
  let market = []
  let length = Int::min(values.length(), benchmark.length())
  for index in 0..<length {
    if benchmark[index] > 0.0 {
      portfolio.push(values[index])
      market.push(benchmark[index])
    }
  }
  let denominator = arithmetic_mean(market)
  if denominator == 0.0 {
    0.0
  } else {
    arithmetic_mean(portfolio) / denominator
  }
}

///|
pub fn down_capture(
  values : Array[Double],
  benchmark : Array[Double],
) -> Double {
  let portfolio = []
  let market = []
  let length = Int::min(values.length(), benchmark.length())
  for index in 0..<length {
    if benchmark[index] < 0.0 {
      portfolio.push(values[index])
      market.push(benchmark[index])
    }
  }
  let denominator = arithmetic_mean(market)
  if denominator == 0.0 {
    0.0
  } else {
    arithmetic_mean(portfolio) / denominator
  }
}

///|
pub fn hit_rate(values : Array[Double], threshold : Double) -> Double {
  if values.length() == 0 {
    0.0
  } else {
    let mut hits = 0
    for value in values {
      if value > threshold {
        hits = hits + 1
      }
    }
    hits.to_double() / values.length().to_double()
  }
}

///|
pub fn downside_share(values : Array[Double], threshold : Double) -> Double {
  if values.length() == 0 {
    0.0
  } else {
    let mut count = 0
    for value in values {
      if value < threshold {
        count = count + 1
      }
    }
    count.to_double() / values.length().to_double()
  }
}

///|
pub fn percentile_rank(values : Array[Double], observation : Double) -> Double {
  let clean = finite_values(values)
  if clean.length() == 0 {
    0.0
  } else {
    let mut count = 0
    for value in clean {
      if value <= observation {
        count = count + 1
      }
    }
    count.to_double() / clean.length().to_double()
  }
}
