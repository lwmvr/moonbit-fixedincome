///|
pub(all) enum ExerciseEvent {
  Call(@types.Date, Double)
  Put(@types.Date, Double)
} derive(@debug.Debug)

///|
pub fn ExerciseEvent::call(date : @types.Date, price : Double) -> ExerciseEvent {
  Call(date, price)
}

///|
pub fn ExerciseEvent::put(date : @types.Date, price : Double) -> ExerciseEvent {
  Put(date, price)
}

///|
pub fn ExerciseEvent::date(self : ExerciseEvent) -> @types.Date {
  match self {
    Call(date, _) => date
    Put(date, _) => date
  }
}

///|
pub fn ExerciseEvent::price(self : ExerciseEvent) -> Double {
  match self {
    Call(_, price) => price
    Put(_, price) => price
  }
}

///|
pub(all) struct ExerciseSchedule {
  events : Array[ExerciseEvent]
} derive(@debug.Debug)

///|
pub fn ExerciseSchedule::new(
  events : Array[ExerciseEvent],
) -> Result[ExerciseSchedule, @types.DomainError] {
  for index in 0..<events.length() {
    let event = events[index]
    if event.price() <= 0.0 || event.price().is_nan() || event.price().is_inf() {
      return Err(@types.InvalidSchedule)
    }
    if index > 0 && events[index - 1].date() >= event.date() {
      return Err(@types.InvalidSchedule)
    }
  }
  Ok({ events, })
}

///|
pub fn ExerciseSchedule::events(
  self : ExerciseSchedule,
) -> Array[ExerciseEvent] {
  self.events
}

///|
pub fn ExerciseSchedule::first_after(
  self : ExerciseSchedule,
  settlement : @types.Date,
) -> ExerciseEvent? {
  for event in self.events {
    if event.date() > settlement {
      return Some(event)
    }
  }
  None
}
