// swift-tools-version: 6.0

import PackageDescription

// The source is a link to the fork in cisum, which has to be checked out next to Venn.
// It is not copied here because the code has no licence: see FORK.md in that folder.
let package = Package(
    name: "LiquidGlassKit",
    platforms: [.iOS(.v17)],
    products: [.library(name: "LiquidGlassKit", targets: ["LiquidGlassKit"])],
    targets: [.target(name: "LiquidGlassKit", exclude: ["FORK.md"])]
)
