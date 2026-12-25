import Foundation
import Models

extension MovementPattern {
  var title: String {
    switch self {
    case .squat: String(localized: "Squat")
    case .lunge: String(localized: "Lunge")
    case .hinge: String(localized: "Hinge")
    case .pushHorizontal: String(localized: "Push")
    case .pushVertical: String(localized: "Overhead push")
    case .pullHorizontal: String(localized: "Row")
    case .pullVertical: String(localized: "Pull")
    case .core: String(localized: "Core")
    case .carry: String(localized: "Carry")
    case .jump: String(localized: "Jump")
    case .sled: String(localized: "Sled")
    case .fullBody: String(localized: "Full body")
    case .mono: String(localized: "Engine")
    }
  }
}
