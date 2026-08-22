///|
pub(all) enum ReportError {
  InvalidReport
  DuplicateMetric
  MissingMetric
} derive(Eq, @debug.Debug)

///|
pub(all) struct ReportRow {
  name : String
  value : Double
  unit : String
} derive(@debug.Debug)

///|
pub fn ReportRow::new(
  name : String,
  value : Double,
  unit : String,
) -> Result[ReportRow, ReportError] {
  if name.is_empty() || unit.is_empty() || value.is_nan() || value.is_inf() {
    Err(InvalidReport)
  } else {
    Ok({ name, value, unit })
  }
}

///|
pub fn ReportRow::name(self : ReportRow) -> String {
  self.name
}

///|
pub fn ReportRow::value(self : ReportRow) -> Double {
  self.value
}

///|
pub fn ReportRow::unit(self : ReportRow) -> String {
  self.unit
}

///|
pub(all) struct ReportTable {
  title : String
  rows : Array[ReportRow]
} derive(@debug.Debug)

///|
pub fn ReportTable::new(title : String) -> Result[ReportTable, ReportError] {
  if title.is_empty() {
    Err(InvalidReport)
  } else {
    Ok({ title, rows: [] })
  }
}

///|
pub fn ReportTable::title(self : ReportTable) -> String {
  self.title
}

///|
pub fn ReportTable::rows(self : ReportTable) -> Array[ReportRow] {
  self.rows
}

///|
pub fn ReportTable::count(self : ReportTable) -> Int {
  self.rows.length()
}

///|
pub fn ReportTable::add(
  self : ReportTable,
  name : String,
  value : Double,
  unit : String,
) -> Result[Unit, ReportError] {
  for row in self.rows {
    if row.name == name {
      return Err(DuplicateMetric)
    }
  }
  match ReportRow::new(name, value, unit) {
    Ok(row) => {
      self.rows.push(row)
      Ok(())
    }
    Err(error) => Err(error)
  }
}

///|
pub fn ReportTable::row(
  self : ReportTable,
  index : Int,
) -> Result[ReportRow, ReportError] {
  if index < 0 || index >= self.rows.length() {
    Err(MissingMetric)
  } else {
    Ok(self.rows[index])
  }
}

///|
pub fn ReportTable::find(
  self : ReportTable,
  name : String,
) -> Result[ReportRow, ReportError] {
  for row in self.rows {
    if row.name == name {
      return Ok(row)
    }
  }
  Err(MissingMetric)
}

///|
pub fn ReportTable::total(self : ReportTable) -> Double {
  let mut result = 0.0
  for row in self.rows {
    result = result + row.value
  }
  result
}

///|
pub fn ReportTable::average(self : ReportTable) -> Double {
  if self.rows.length() == 0 {
    0.0
  } else {
    self.total() / self.rows.length().to_double()
  }
}

///|
pub fn ReportTable::maximum(self : ReportTable) -> Double {
  if self.rows.length() == 0 {
    0.0
  } else {
    let mut result = self.rows[0].value
    for row in self.rows {
      result = Double::max(result, row.value)
    }
    result
  }
}

///|
pub fn ReportTable::minimum(self : ReportTable) -> Double {
  if self.rows.length() == 0 {
    0.0
  } else {
    let mut result = self.rows[0].value
    for row in self.rows {
      result = Double::min(result, row.value)
    }
    result
  }
}

///|
fn csv_escape(value : String) -> String {
  if value.contains(",") || value.contains("\"") {
    "\"" + value.replace(old="\"", new="\"\"") + "\""
  } else {
    value
  }
}

///|
pub fn ReportTable::to_csv(self : ReportTable) -> String {
  let mut result = "name,value,unit\n"
  for row in self.rows {
    result = result +
      csv_escape(row.name) +
      "," +
      row.value.to_string() +
      "," +
      csv_escape(row.unit) +
      "\n"
  }
  result
}

///|
pub fn ReportTable::scaled(
  self : ReportTable,
  factor : Double,
) -> Result[ReportTable, ReportError] {
  if factor.is_nan() || factor.is_inf() {
    return Err(InvalidReport)
  }
  let result = ReportTable::new(self.title).unwrap()
  for row in self.rows {
    result.add(row.name, row.value * factor, row.unit).unwrap()
  }
  Ok(result)
}
