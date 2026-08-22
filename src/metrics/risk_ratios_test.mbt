///|
test "risk ratios handle empty and finite inputs" {
  inspect(arithmetic_mean([]), content="0")
  inspect(cumulative_return([0.1, 0.2]), content="0.32000000000000006")
  inspect(positive_share([-1.0, 1.0, 2.0]), content="0.6666666666666666")
}

///|
test "risk ratios compute dispersion" {
  inspect(variance([1.0, 2.0, 3.0]), content="0.6666666666666666")
  inspect(sample_variance([1.0, 2.0, 3.0]), content="1")
  inspect(volatility([1.0, 2.0, 3.0]), content="1")
}

///|
test "risk ratios compute downside and drawdown" {
  inspect(downside_deviation([-0.1, 0.1], 0.0), content="0.07071067811865477")
  inspect(maximum_drawdown([0.1, -0.2, 0.1]), content="0.19999999999999996")
  inspect(recovery_period([0.1, -0.2, -0.1, 0.5]), content="2")
}

///|
test "risk ratios clamp percentile" {
  inspect(percentile([3.0, 1.0, 2.0], 0.0), content="1")
  inspect(median([3.0, 1.0, 2.0]), content="2")
  inspect(percentile([3.0, 1.0, 2.0], 2.0), content="3")
}

///|
test "risk ratios compute relationships" {
  inspect(tracking_error([0.1, 0.2], [0.0, 0.1]), content="0")
  inspect(correlation([1.0, 2.0, 3.0], [2.0, 4.0, 6.0]), content="1")
  inspect(beta([1.0, 2.0, 3.0], [2.0, 4.0, 6.0]), content="0.5")
}

///|
test "risk ratios expose tail metrics" {
  inspect(best_period([-1.0, 0.5]), content="0.5")
  inspect(worst_period([-1.0, 0.5]), content="-1")
  inspect(value_at_risk([-0.1, 0.0, 0.2], 0.0), content="0.1")
  inspect(expected_shortfall([-0.1, 0.0, 0.2], 0.5), content="0.05")
}
