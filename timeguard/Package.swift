// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TimeGuard",
    platforms: [
        .macOS(.v14),
        .iOS(.v17)
    ],
    products: [
        .library(name: "CoreModels", targets: ["CoreModels"]),
        .library(name: "Templates", targets: ["Templates"]),
        .library(name: "RulesEngine", targets: ["RulesEngine"]),
        .library(name: "CalendarKit", targets: ["CalendarKit"]),
        .library(name: "NotesInterop", targets: ["NotesInterop"]),
        .library(name: "TimeGuardCore", targets: ["TimeGuardCore"])
    ],
    targets: [
        .target(name: "CoreModels"),
        .target(name: "Templates", dependencies: ["CoreModels"]),
        .target(name: "RulesEngine", dependencies: ["CoreModels"]),
        .target(name: "CalendarKit", dependencies: ["CoreModels", "RulesEngine"]),
        .target(name: "NotesInterop", dependencies: ["CoreModels", "Templates"]),
        .target(name: "TimeGuardCore", dependencies: ["CoreModels", "RulesEngine", "CalendarKit", "NotesInterop"])
    ]
)
