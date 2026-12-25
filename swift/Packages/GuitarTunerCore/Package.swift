// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "GuitarTunerCore",
  platforms: [.iOS(.v26), .macOS(.v26)],
  products: [
    .library(name: "GuitarTunerCore", targets: ["GuitarTunerCore"])
  ],
  targets: [
    // Pure domain: strings, note math, pitch detection and tone synthesis. No UI.
    .target(name: "GuitarTunerCore"),
    .testTarget(name: "GuitarTunerCoreTests", dependencies: ["GuitarTunerCore"]),
  ]
)
