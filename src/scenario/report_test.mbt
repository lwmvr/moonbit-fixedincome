///|
test "scenario report sums row changes" {
  let report = ScenarioReport::new([
    ReportRow::new("parallel_up", 99.0, -1.0),
    ReportRow::new("parallel_down", 101.0, 1.0),
  ]).unwrap()
  assert_true(
    @types.Tolerance::new(0.000001).is_close(report.total_change(), 0.0),
  )
}
