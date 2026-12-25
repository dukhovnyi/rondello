extension Duration {
  /// "52 min", "1 hr, 5 min"; under a minute counts as one.
  var minutesText: String {
    max(self, .seconds(60)).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
  }
}
