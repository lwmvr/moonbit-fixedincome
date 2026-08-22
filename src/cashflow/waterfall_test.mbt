///|
test "waterfall pays senior targets before junior targets" {
  let steps = [
    WaterfallStep::new(JuniorPrincipal, 2, 80.0).unwrap(),
    WaterfallStep::new(SeniorInterest, 1, 30.0).unwrap(),
  ]
  let allocations = apply_waterfall(50.0, steps).unwrap()
  assert_true(allocations[0].amount == 30.0)
  assert_true(allocations[1].amount == 20.0)
  assert_true(waterfall_allocated(allocations) == 50.0)
}

///|
test "waterfall rejects negative availability" {
  match apply_waterfall(-1.0, []) {
    Ok(_) => fail("negative availability must fail")
    Err(_) => ()
  }
}
