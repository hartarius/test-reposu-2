// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "FuarPlatform",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "FuarPlatform",
            targets: ["FuarPlatform"]
        ),
    ],
    dependencies: [
        // Supabase Swift SDK
        .package(url: "https://github.com/supabase/supabase-swift.git", from: "2.5.0"),
        
        // Async algorithms for stream handling
        .package(url: "https://github.com/apple/swift-async-algorithms.git", from: "1.0.0"),
        
        // Networking & Image loading
        .package(url: "https://github.com/kean/Nuke.git", from: "12.4.0"),
        
        // Keychain access for secure storage
        .package(url: "https://github.com/kishikawakatsumi/KeychainAccess.git", from: "4.2.2"),
    ],
    targets: [
        .target(
            name: "FuarPlatform",
            dependencies: [
                .product(name: "Supabase", package: "supabase-swift"),
                .product(name: "AsyncAlgorithms", package: "swift-async-algorithms"),
                .product(name: "NukeUI", package: "Nuke"),
                "KeychainAccess",
            ],
            path: "Sources"
        ),
        .testTarget(
            name: "FuarPlatformTests",
            dependencies: ["FuarPlatform"],
            path: "Tests"
        ),
    ]
)
