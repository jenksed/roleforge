// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "RoleForge",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "RoleForge", targets: ["RoleForgeApp"]),
        .library(name: "RoleForgeCore", targets: ["RoleForgeCore"])
    ],
    targets: [
        .executableTarget(
            name: "RoleForgeApp",
            dependencies: ["RoleForgeCore"],
            path: "Sources/RoleForgeApp",
            sources: ["RoleForgeApp.swift"]
        ),
        .target(
            name: "RoleForgeCore",
            path: "Sources/RoleForgeCore"
        ),
        .testTarget(
            name: "RoleForgeCoreTests",
            dependencies: ["RoleForgeCore"],
            path: "Tests/RoleForgeCoreTests",
            swiftSettings: [
                .unsafeFlags([
                    "-F",
                    "/Library/Developer/CommandLineTools/Library/Developer/Frameworks"
                ])
            ],
            linkerSettings: [
                .unsafeFlags([
                    "-F",
                    "/Library/Developer/CommandLineTools/Library/Developer/Frameworks",
                    "-Xlinker",
                    "-rpath",
                    "-Xlinker",
                    "/Library/Developer/CommandLineTools/Library/Developer/Frameworks"
                ]),
                .linkedFramework("Testing")
            ]
        )
    ]
)
