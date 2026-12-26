// swift-tools-version: 6.2
import PackageDescription

// Layers (arrows point inward only):
//   App target → AppFeature → <X>Feature → <X>Client / Models / DesignSystem / EquipmentUI
//   App target → LiveDependencies → <X>ClientLive → LocalDatabase (GRDB)
// Nothing but the app target and `*Tests` imports a `*Live` target or `LocalDatabase`.

let package = Package(
  name: "Packages",
  platforms: [.iOS(.v17)],
  products: [
    // App
    .library(name: "AppFeature", targets: ["AppFeature"]),
    .library(name: "LiveDependencies", targets: ["LiveDependencies"]),
    // Design
    .library(name: "DesignSystem", targets: ["DesignSystem"]),
    .library(name: "DesignSystemPlaybook", targets: ["DesignSystemPlaybook"]),
  ],
  dependencies: [
    .package(url: "https://github.com/groue/GRDB.swift", from: "7.12.0"),
    .package(url: "https://github.com/pointfreeco/swift-custom-dump", from: "1.7.0"),
    .package(url: "https://github.com/pointfreeco/swift-dependencies", from: "1.17.0"),
    .package(url: "https://github.com/pointfreeco/swift-issue-reporting", from: "2.0.0"),
    .package(url: "https://github.com/pointfreeco/swift-navigation", from: "2.11.0"),
    .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.18.0"),
    .package(url: "https://github.com/pointfreeco/swift-tagged", from: "0.10.0"),
  ],
  targets: [
    // MARK: Domain

    .target(
      name: "Models",
      dependencies: [
        .product(name: "Tagged", package: "swift-tagged"),
      ]
    ),
    .testTarget(
      name: "ModelsTests",
      dependencies: [
        "Models",
        "TestSupport",
        .product(name: "CustomDump", package: "swift-custom-dump"),
      ]
    ),

    // Bundled training content (JSON) and its loader.
    .target(
      name: "ExerciseLibrary",
      dependencies: ["Models"],
      resources: [.process("Resources")]
    ),
    .testTarget(
      name: "ExerciseLibraryTests",
      dependencies: ["ExerciseLibrary", "Models"]
    ),
    // Pure rules: builds and validates workouts. No side effects, no Dependencies, no SwiftUI.
    .target(
      name: "Programming",
      dependencies: [
        "Models",
        .product(name: "Tagged", package: "swift-tagged"),
      ]
    ),
    .testTarget(
      name: "ProgrammingTests",
      dependencies: ["Programming", "ExerciseLibrary", "Models", "TestSupport"]
    ),

    // MARK: Client interfaces (ports)

    .target(
      name: "UserClient",
      dependencies: [
        "Models",
        .product(name: "Dependencies", package: "swift-dependencies"),
        .product(name: "DependenciesMacros", package: "swift-dependencies"),
      ]
    ),
    .target(
      name: "AppUsageClient",
      dependencies: [
        "Models",
        .product(name: "Dependencies", package: "swift-dependencies"),
        .product(name: "DependenciesMacros", package: "swift-dependencies"),
      ]
    ),

    .target(
      name: "GymClient",
      dependencies: [
        "Models",
        .product(name: "Dependencies", package: "swift-dependencies"),
        .product(name: "DependenciesMacros", package: "swift-dependencies"),
      ]
    ),
    .target(
      name: "PlanClient",
      dependencies: [
        "Models",
        .product(name: "Dependencies", package: "swift-dependencies"),
        .product(name: "DependenciesMacros", package: "swift-dependencies"),
      ]
    ),
    .target(
      name: "LoggerClient",
      dependencies: [
        .product(name: "Dependencies", package: "swift-dependencies"),
        .product(name: "DependenciesMacros", package: "swift-dependencies"),
      ]
    ),

    // Which app icon is on the Home Screen.
    .target(
      name: "AppIconClient",
      dependencies: [
        .product(name: "Dependencies", package: "swift-dependencies"),
        .product(name: "DependenciesMacros", package: "swift-dependencies"),
      ]
    ),

    // MARK: Data (adapters). Only the app target links these, through `LiveDependencies`.

    // The single on-device SQLite database: connection, file location, versioned migrations.
    // Every future store (gyms, equipment, workout log, drafts) adds tables here and records in its `*Live`.
    .target(
      name: "LocalDatabase",
      dependencies: [
        .product(name: "GRDB", package: "GRDB.swift"),
        .product(name: "Dependencies", package: "swift-dependencies"),
      ]
    ),
    .testTarget(
      name: "LocalDatabaseTests",
      dependencies: [
        "LocalDatabase",
        .product(name: "GRDB", package: "GRDB.swift"),
      ]
    ),
    .target(
      name: "UserClientLive",
      dependencies: [
        "UserClient",
        "LocalDatabase",
        "Models",
        .product(name: "GRDB", package: "GRDB.swift"),
        .product(name: "Dependencies", package: "swift-dependencies"),
      ]
    ),
    .testTarget(
      name: "UserClientLiveTests",
      dependencies: [
        "UserClientLive",
        "TestSupport",
        .product(name: "GRDB", package: "GRDB.swift"),
        .product(name: "DependenciesTestSupport", package: "swift-dependencies"),
        .product(name: "CustomDump", package: "swift-custom-dump"),
      ]
    ),
    .target(
      name: "AppUsageClientLive",
      dependencies: [
        "AppUsageClient",
        "LocalDatabase",
        "Models",
        .product(name: "GRDB", package: "GRDB.swift"),
        .product(name: "Dependencies", package: "swift-dependencies"),
      ]
    ),
    .testTarget(
      name: "AppUsageClientLiveTests",
      dependencies: [
        "AppUsageClientLive",
        .product(name: "DependenciesTestSupport", package: "swift-dependencies"),
        .product(name: "CustomDump", package: "swift-custom-dump"),
      ]
    ),
    .target(
      name: "GymClientLive",
      dependencies: [
        "GymClient",
        "LocalDatabase",
        "Models",
        .product(name: "GRDB", package: "GRDB.swift"),
        .product(name: "Dependencies", package: "swift-dependencies"),
      ]
    ),
    .testTarget(
      name: "GymClientLiveTests",
      dependencies: [
        "GymClientLive",
        "TestSupport",
        "LocalDatabase",
        .product(name: "GRDB", package: "GRDB.swift"),
        .product(name: "DependenciesTestSupport", package: "swift-dependencies"),
        .product(name: "CustomDump", package: "swift-custom-dump"),
      ]
    ),
    // Runs the workout engine and keeps the log of started sessions.
    .target(
      name: "PlanClientLive",
      dependencies: [
        "PlanClient",
        "ExerciseLibrary",
        "LocalDatabase",
        "LoggerClient",
        "Models",
        "Programming",
        .product(name: "GRDB", package: "GRDB.swift"),
        .product(name: "Dependencies", package: "swift-dependencies"),
        .product(name: "IssueReporting", package: "swift-issue-reporting"),
      ]
    ),
    .testTarget(
      name: "PlanClientLiveTests",
      dependencies: [
        "PlanClientLive",
        "TestSupport",
        "LocalDatabase",
        .product(name: "GRDB", package: "GRDB.swift"),
        .product(name: "DependenciesTestSupport", package: "swift-dependencies"),
        .product(name: "CustomDump", package: "swift-custom-dump"),
      ]
    ),
    .target(
      name: "LoggerClientLive",
      dependencies: [
        "LoggerClient",
        .product(name: "Dependencies", package: "swift-dependencies"),
      ]
    ),
    .target(
      name: "AppIconClientLive",
      dependencies: [
        "AppIconClient",
        .product(name: "Dependencies", package: "swift-dependencies"),
      ]
    ),
    // Umbrella the app target imports so every `liveValue` is linked and registered.
    .target(
      name: "LiveDependencies",
      dependencies: [
        "LocalDatabase",
        "UserClientLive",
        "AppUsageClientLive",
        "GymClientLive",
        "PlanClientLive",
        "LoggerClientLive",
        "AppIconClientLive",
      ]
    ),

    // MARK: Features

    .target(
      name: "OnboardingFeature",
      dependencies: [
        "Models",
        "UserClient",
        "LoggerClient",
        "DesignSystem",
        .product(name: "SwiftUINavigation", package: "swift-navigation"),
        .product(name: "IssueReporting", package: "swift-issue-reporting"),
      ],
      resources: [.process("Resources")],
      swiftSettings: [.defaultIsolation(MainActor.self)]
    ),
    .testTarget(
      name: "OnboardingFeatureTests",
      dependencies: [
        "OnboardingFeature",
        "TestSupport",
        .product(name: "DependenciesTestSupport", package: "swift-dependencies"),
        .product(name: "CustomDump", package: "swift-custom-dump"),
      ]
    ),
    .target(
      name: "GymsFeature",
      dependencies: [
        "Models",
        "UserClient",
        "GymClient",
        "LoggerClient",
        "DesignSystem",
        "EquipmentUI",
        .product(name: "SwiftUINavigation", package: "swift-navigation"),
        .product(name: "IssueReporting", package: "swift-issue-reporting"),
      ],
      swiftSettings: [.defaultIsolation(MainActor.self)]
    ),
    .testTarget(
      name: "GymsFeatureTests",
      dependencies: [
        "GymsFeature",
        "TestSupport",
        .product(name: "DependenciesTestSupport", package: "swift-dependencies"),
        .product(name: "CustomDump", package: "swift-custom-dump"),
      ]
    ),
    .target(
      name: "PlanFeature",
      dependencies: [
        "Models",
        "PlanClient",
        "UserClient",
        "GymClient",
        "LoggerClient",
        "DesignSystem",
        "EquipmentUI",
        .product(name: "SwiftUINavigation", package: "swift-navigation"),
        .product(name: "IssueReporting", package: "swift-issue-reporting"),
      ],
      resources: [.process("Resources")],
      swiftSettings: [.defaultIsolation(MainActor.self)]
    ),
    .testTarget(
      name: "PlanFeatureTests",
      dependencies: [
        "PlanFeature",
        "ExerciseLibrary",
        "TestSupport",
        .product(name: "DependenciesTestSupport", package: "swift-dependencies"),
        .product(name: "CustomDump", package: "swift-custom-dump"),
      ]
    ),
    .target(
      name: "SettingsFeature",
      dependencies: [
        "Models",
        "AppIconClient",
        "UserClient",
        "LoggerClient",
        "DesignSystem",
        .product(name: "SwiftUINavigation", package: "swift-navigation"),
        .product(name: "IssueReporting", package: "swift-issue-reporting"),
      ],
      swiftSettings: [.defaultIsolation(MainActor.self)]
    ),
    .testTarget(
      name: "SettingsFeatureTests",
      dependencies: [
        "SettingsFeature",
        "TestSupport",
        .product(name: "DependenciesTestSupport", package: "swift-dependencies"),
        .product(name: "CustomDump", package: "swift-custom-dump"),
      ]
    ),
    .target(
      name: "AppFeature",
      dependencies: [
        "Models",
        "UserClient",
        "GymClient",
        "AppUsageClient",
        "LoggerClient",
        "OnboardingFeature",
        "GymsFeature",
        "PlanFeature",
        "SettingsFeature",
        "DesignSystem",
        .product(name: "SwiftUINavigation", package: "swift-navigation"),
        .product(name: "IssueReporting", package: "swift-issue-reporting"),
      ],
      swiftSettings: [.defaultIsolation(MainActor.self)]
    ),
    .testTarget(
      name: "AppFeatureTests",
      dependencies: [
        "AppFeature",
        "TestSupport",
        .product(name: "DependenciesTestSupport", package: "swift-dependencies"),
        .product(name: "CustomDump", package: "swift-custom-dump"),
      ]
    ),

    // MARK: UI
    // No `.defaultIsolation(MainActor.self)` here: tokens are nonisolated value types that
    // SwiftUI resolves from any context; views are main-actor isolated through `View` anyway.
    .target(
      name: "DesignSystem",
      resources: [.copy("Resources/Fonts")]
    ),
    .testTarget(
      name: "DesignSystemTests",
      dependencies: ["DesignSystem"]
    ),

    // Names and glyphs of gym equipment, shared by the features that show it.
    .target(
      name: "EquipmentUI",
      dependencies: ["Models"],
      resources: [.process("Resources")],
      swiftSettings: [.defaultIsolation(MainActor.self)]
    ),
    .testTarget(
      name: "EquipmentUITests",
      dependencies: ["EquipmentUI"]
    ),

    // MARK: Tools

    // Deterministic fixtures (`.mock`) for tests. Never linked by production targets.
    .target(
      name: "TestSupport",
      dependencies: [
        "Models",
        .product(name: "Dependencies", package: "swift-dependencies"),
      ]
    ),
    // Component catalog for the Playbook app (and the snapshot tests). Never linked by the Rondello app.
    .target(
      name: "DesignSystemPlaybook",
      dependencies: ["DesignSystem"]
    ),
    .testTarget(
      name: "DesignSystemPlaybookTests",
      dependencies: [
        "DesignSystemPlaybook",
        .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
      ],
      exclude: ["__Snapshots__"]
    ),
  ],
  swiftLanguageModes: [.v6]
)
