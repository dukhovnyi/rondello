import DesignSystem
import Models

extension TrainingCategory {
  var designCategory: DSCategory {
    switch self {
    case .strength: .strength
    case .metcon: .metcon
    case .engine: .engine
    }
  }
}
