import Models

/// The next session with its blocks and time decided, before exercises are picked.
struct SessionDraft {
  var mode: WorkoutPlan.Mode
  var position: SessionPosition?
  var warmUpMinutes: Int
  var coolDownMinutes: Int
  var blocks: [BlockDraft]
  var returning: ReturnStatus?

  /// "Legs & Metcon".
  var title: String {
    Self.title(mode: mode, focuses: blocks.map(\.template.focus))
  }

  static func title(mode: WorkoutPlan.Mode, focuses all: [String]) -> String {
    if mode == .light { return "Easy day" }
    var focuses: [String] = []
    for focus in all where !focuses.contains(focus) { focuses.append(focus) }
    // Core is an extra, unless it is all there is.
    let main = focuses.filter { $0 != "Core" }
    return (main.isEmpty ? focuses : main).prefix(2).joined(separator: " & ")
  }
}
