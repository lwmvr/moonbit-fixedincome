///|
test "report table keeps insertion order" {
  let table = ReportTable::new("risk").unwrap()
  table.add("duration", 4.5, "years").unwrap()
  table.add("dv01", 12.0, "USD").unwrap()
  inspect(table.count(), content="2")
  inspect(table.row(0).unwrap().name, content="duration")
}

///|
test "report table rejects duplicate names" {
  let table = ReportTable::new("metrics").unwrap()
  table.add("pv", 100.0, "USD").unwrap()
  inspect(
    match table.add("pv", 101.0, "USD") {
      Err(DuplicateMetric) => true
      _ => false
    },
    content="true",
  )
}

///|
test "report table summarizes values" {
  let table = ReportTable::new("metrics").unwrap()
  table.add("a", 1.0, "x").unwrap()
  table.add("b", 3.0, "x").unwrap()
  inspect(table.total(), content="4")
  inspect(table.average(), content="2")
  inspect(table.maximum(), content="3")
  inspect(table.minimum(), content="1")
}

///|
test "report table escapes csv fields" {
  let table = ReportTable::new("metrics").unwrap()
  table.add("price,clean", 100.0, "USD").unwrap()
  inspect(table.to_csv(), content="name,value,unit\n\"price,clean\",100,USD\n")
}

///|
test "report table rejects invalid metadata" {
  inspect(
    match ReportTable::new("") {
      Err(InvalidReport) => true
      _ => false
    },
    content="true",
  )
  let table = ReportTable::new("x").unwrap()
  inspect(
    match table.add("", 1.0, "u") {
      Err(InvalidReport) => true
      _ => false
    },
    content="true",
  )
  inspect(
    match table.add("x", @double.not_a_number, "u") {
      Err(InvalidReport) => true
      _ => false
    },
    content="true",
  )
}
