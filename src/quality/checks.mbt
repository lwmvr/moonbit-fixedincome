///|
pub(all) enum CheckSeverity {
  Info
  Warning
  Error
} derive(Eq, @debug.Debug)

///|
pub(all) struct CheckFinding {
  code : String
  severity : CheckSeverity
  message : String
} derive(@debug.Debug)

///|
pub fn CheckFinding::new(
  code : String,
  severity : CheckSeverity,
  message : String,
) -> CheckFinding {
  { code, severity, message }
}

///|
pub fn CheckFinding::is_error(self : CheckFinding) -> Bool {
  self.severity == Error
}

///|
pub(all) struct CheckReport {
  findings : Array[CheckFinding]
} derive(@debug.Debug)

///|
pub fn CheckReport::new() -> CheckReport {
  { findings: [] }
}

///|
pub fn CheckReport::add(
  self : CheckReport,
  finding : CheckFinding,
) -> CheckReport {
  let findings = self.findings.copy()
  findings.push(finding)
  { findings, }
}

///|
pub fn CheckReport::findings(self : CheckReport) -> Array[CheckFinding] {
  self.findings
}

///|
pub fn CheckReport::count(self : CheckReport) -> Int {
  self.findings.length()
}

///|
pub fn CheckReport::error_count(self : CheckReport) -> Int {
  let mut count = 0
  for finding in self.findings {
    if finding.is_error() {
      count = count + 1
    }
  }
  count
}

///|
pub fn CheckReport::has_errors(self : CheckReport) -> Bool {
  self.error_count() > 0
}

///|
pub fn check_cash_flows(
  flows : Array[@cashflow.CashFlow],
  reference : @types.Date,
) -> CheckReport {
  let report = CheckReport::new()
  let report = if flows.length() == 0 {
    report.add(CheckFinding::new("CF001", Error, "cash-flow stream is empty"))
  } else {
    report
  }
  let mut previous = reference
  let mut result = report
  for flow in flows {
    if flow.payment_date <= previous {
      result = result.add(
        CheckFinding::new(
          "CF002",
          Warning,
          "cash-flow dates are not strictly increasing",
        ),
      )
    }
    if flow.amount.is_nan() || flow.amount.is_inf() {
      result = result.add(
        CheckFinding::new("CF003", Error, "cash-flow amount is non-finite"),
      )
    }
    previous = flow.payment_date
  }
  result
}

///|
pub fn check_curve(
  curve : @curve.DiscountCurve,
  date : @types.Date,
) -> CheckReport {
  let report = CheckReport::new()
  match curve.discount_factor(date) {
    Ok(value) =>
      if value <= 0.0 || value > 1.0 {
        report.add(
          CheckFinding::new(
            "CV001",
            Error,
            "discount factor outside valid range",
          ),
        )
      } else {
        report
      }
    Err(_) =>
      report.add(
        CheckFinding::new("CV002", Error, "curve cannot value requested date"),
      )
  }
}

///|
pub fn combine_reports(reports : Array[CheckReport]) -> CheckReport {
  let combined = CheckReport::new()
  let mut result = combined
  for report in reports {
    for finding in report.findings() {
      result = result.add(finding)
    }
  }
  result
}
