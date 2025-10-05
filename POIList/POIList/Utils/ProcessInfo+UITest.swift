import Foundation

enum UITestAnalyticsMode {
  case record
  case check
}

extension ProcessInfo {
  /// Used to recognize that UITests are running and that the app behavior needs to be modified accordingly
  var isUITesting: Bool {
    return arguments.contains("isUITesting")
  }
  
  var uiTestMode: UITestAnalyticsMode {
    if self.arguments.contains("ui_test_mode_record") {
      return .record
    }
    return .check
  }
  
  var uiTestName: String? {
    for argument in self.arguments {
      let testNamePrefix = "ui_test_name_"
      if argument.hasPrefix(testNamePrefix) {
        let testName = String(argument[argument.index(argument.startIndex, offsetBy: testNamePrefix.count)...])
        return testName
      }
    }
    return nil
  }
}
