///|
test "payment events expand into dated cash flows" {
  let date = @types.Date::new(2025, 12, 31).unwrap()
  let events = [
    PaymentEvent::interest(date, 12.0, "coupon"),
    PaymentEvent::principal(date, 100.0, "redemption"),
  ]
  let flows = expand_payment_events(events).unwrap()
  assert_eq(flows.length(), 2)
  assert_eq(flows[0].kind, Interest)
  assert_eq(flows[1].kind, Principal)
}
