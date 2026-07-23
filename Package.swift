// swift-tools-version: 6.1
import PackageDescription

enum Framework: String, CaseIterable {
    case tradecore = "Tradecore"
    case tradecoreAmazon = "TradecoreAmazon"
    case tradecoreGoogleInteractiveMediaAds = "TradecoreGoogleInteractiveMediaAds"
    case tradecoreGoogleMobileAds = "TradecoreGoogleMobileAds"
    case tradecorePrebid = "TradecorePrebid"
}

let VERSION = "1.3.19"
let CHECKSUMS: [String: String] = [
    "Tradecore": "a38a40b88128ef5bad5f298ae1c68dbc7f0520a17be25df7bde3353cb08479ba",
    "TradecoreAmazon": "8c62a24d58c52c2780072618ea5d1564034f0052352f4d68c0327170b57f5356",
    "TradecoreGoogleInteractiveMediaAds": "95dc4cb22c7f26c62a3f6670ea891cfa29e8f3baa6903fd49220f14a71fa0767",
    "TradecoreGoogleMobileAds": "cddcead3c409878f189e1313e5269866d5e9340d4a74765a77b299ef1d8da1dd",
    "TradecorePrebid": "e0f3741023a1ddd4c8cbe6ac9954c35036e487222e4366dc9f686a218f0f2144"
]

func wrapperName(_ framework: Framework) -> String {
    "\(framework.rawValue)_Wrapper"
}

func binaryName(_ framework: Framework) -> String {
    "\(framework.rawValue)_Binary"
}

func binaryURL(_ framework: Framework) -> String {
    "https://tradecore-v2.s3.eu-west-2.amazonaws.com/ios/\(VERSION)/\(framework.rawValue).xcframework.zip"
}

func wrapperDependencies(for framework: Framework) -> [Target.Dependency] {
    let tradecoreBinary: Target.Dependency = .byName(name: binaryName(.tradecore))
    
    switch framework {
    case .tradecore:
        return [tradecoreBinary]
    case .tradecoreAmazon:
        return [
            tradecoreBinary,
            .byName(name: binaryName(.tradecoreAmazon)),
            .product(name: "DTBiOSSDK", package: "tradecore-sdk-ios-aps")
        ]
    case .tradecoreGoogleInteractiveMediaAds:
        return [
            tradecoreBinary,
            .byName(name: binaryName(.tradecoreGoogleInteractiveMediaAds)),
            .product(name: "GoogleInteractiveMediaAds", package: "swift-package-manager-google-interactive-media-ads-ios")
        ]
    case .tradecoreGoogleMobileAds:
        return [
            tradecoreBinary,
            .byName(name: binaryName(.tradecoreGoogleMobileAds)),
            .product(name: "GoogleMobileAds", package: "swift-package-manager-google-mobile-ads")
        ]
    case .tradecorePrebid:
        return [
            tradecoreBinary,
            .byName(name: binaryName(.tradecorePrebid)),
            .product(name: "PrebidMobile", package: "prebid-mobile-ios")
        ]
    }
}

// MARK: - Targets

let binaryTargets: [Target] = Framework.allCases.map { framework in
    .binaryTarget(
        name: binaryName(framework),
        url: binaryURL(framework),
        checksum: CHECKSUMS[framework.rawValue]!
    )
}

let wrapperTargets: [Target] = Framework.allCases.map { framework in
    .target(
        name: wrapperName(framework),
        dependencies: wrapperDependencies(for: framework),
        path: "Sources/\(framework.rawValue)"
    )
}

// MARK: - Package

let package = Package(
    name: "Tradecore",
    platforms: [
        .iOS(.v15)
    ],
    products: Framework.allCases.map { framework in
        .library(
            name: framework.rawValue,
            targets: [wrapperName(framework)]
        )
    },
    dependencies: [
        .package(url: "https://github.com/googleads/swift-package-manager-google-mobile-ads.git", .upToNextMajor(from: "13.0.0")),
        .package(url: "https://github.com/googleads/swift-package-manager-google-interactive-media-ads-ios.git", .upToNextMajor(from: "3.18.4")),
        .package(url: "https://github.com/prebid/prebid-mobile-ios.git", .upToNextMajor(from: "3.1.0")),
        .package(url: "https://github.com/TradeHouseMedia/tradecore-sdk-ios-aps.git", .upToNextMajor(from: "5.6.3"))
    ],
    targets: binaryTargets + wrapperTargets
)
