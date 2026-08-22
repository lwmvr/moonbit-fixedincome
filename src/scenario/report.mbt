///|
pub(all) struct ReportRow {
  name : String
  value : Double
  change : Double
} derive(@debug.Debug)

///|
pub fn ReportRow::new(
  name : String,
  value : Double,
  change : Double,
) -> ReportRow {
  { name, value, change }
}

///|
pub(all) struct ScenarioReport {
  rows : Array[ReportRow]
} derive(@debug.Debug)

///|
pub fn ScenarioReport::new(
  rows : Array[ReportRow],
) -> Result[ScenarioReport, @types.DomainError] {
  for index in 0..<rows.length() {
    if rows[index].name.is_empty() ||
      rows[index].value.is_nan() ||
      rows[index].value.is_inf() ||
      rows[index].change.is_nan() ||
      rows[index].change.is_inf() {
      return Err(@types.InvalidSchedule)
    }
    for previous in 0..<index {
      if rows[previous].name == rows[index].name {
        return Err(@types.InvalidSchedule)
      }
    }
  }
  Ok({ rows, })
}

///|
pub fn ScenarioReport::rows(self : ScenarioReport) -> Array[ReportRow] {
  self.rows
}

///|
pub fn ScenarioReport::total_change(self : ScenarioReport) -> Double {
  let mut total = 0.0
  for row in self.rows {
    total = total + row.change
  }
  total
}
