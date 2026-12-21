# Package.swift snippets

```swift
// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "Packages",
  platforms: [.iOS(.v17)],
  products: [
    .library(name: "AppFeature", targets: ["AppFeature"]),
    .library(name: "LiveDependencies", targets: ["GymClientLive", "WorkoutLogClientLive" /* … */]),
  ],
  dependencies: [
    .package(url: "https://github.com/pointfreeco/swift-dependencies", from: "1.0.0"),
    .package(url: "https://github.com/pointfreeco/swift-navigation", from: "2.0.0"),
    .package(url: "https://github.com/pointfreeco/swift-case-paths", from: "1.0.0"),
    .package(url: "https://github.com/pointfreeco/swift-identified-collections", from: "1.0.0"),
    .package(url: "https://github.com/pointfreeco/swift-tagged", from: "0.10.0"),
    .package(url: "https://github.com/pointfreeco/swift-custom-dump", from: "1.0.0"),
    .package(url: "https://github.com/pointfreeco/swift-issue-reporting", from: "1.0.0"),
    .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.0.0"),
  ],
  targets: [
    // MARK: Domain
    .target(name: "Models", dependencies: [
      .product(name: "Tagged", package: "swift-tagged"),
      .product(name: "IdentifiedCollections", package: "swift-identified-collections"),
    ]),
    .target(name: "Programming", dependencies: ["Models"]),
    .testTarget(name: "ProgrammingTests", dependencies: [
      "Programming", "TestSupport",
      .product(name: "CustomDump", package: "swift-custom-dump"),
    ]),

    // MARK: Client interface + live
    .target(name: "GymClient", dependencies: [
      "Models",
      .product(name: "Dependencies", package: "swift-dependencies"),
      .product(name: "DependenciesMacros", package: "swift-dependencies"),
    ]),
    .target(name: "GymClientLive", dependencies: ["GymClient" /* , DB SDK */]),

    // MARK: Feature
    .target(
      name: "GymsFeature",
      dependencies: [
        "Models", "GymClient", "AnalyticsClient", "DesignSystem",
        .product(name: "SwiftUINavigation", package: "swift-navigation"),
        .product(name: "IssueReporting", package: "swift-issue-reporting"),
      ],
      swiftSettings: [.defaultIsolation(MainActor.self)]
    ),
    .testTarget(name: "GymsFeatureTests", dependencies: [
      "GymsFeature", "TestSupport",
      .product(name: "DependenciesTestSupport", package: "swift-dependencies"),
      .product(name: "CustomDump", package: "swift-custom-dump"),
    ]),
  ],
  swiftLanguageModes: [.v6]
)
```

Notes
- The `from:` versions above are floors, not the latest. Before adding a package, check its latest
  release on GitHub / Swift Package Index and use the current major.
- The app target links `AppFeature` and `LiveDependencies` only.
- Importing the `*Live` module in the app target is what registers `liveValue` (interface/live split).
