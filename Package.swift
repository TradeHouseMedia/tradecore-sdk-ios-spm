// swift-tools-version: 6.1
import PackageDescription

enum Framework: String, CaseIterable {
    case tradecore = "Tradecore"
    case tradecoreAmazon = "TradecoreAmazon"
    case tradecoreGoogleInteractiveMediaAds = "TradecoreGoogleInteractiveMediaAds"
    case tradecoreGoogleMobileAds = "TradecoreGoogleMobileAds"
    case tradecorePrebid = "TradecorePrebid"
}

let VERSION = "1.3.20"
let CHECKSUMS: [String: String] = [
    "Tradecore": "e3c911415c87032e8d2b8dfe3eeededad91bed106b095995be0092227f292b80",
    "TradecoreAmazon": "d26c7a17b3fd8b3334bcd02ec6e9c24f34c502b619b5cf778dec8b8cc9d601d9",
    "TradecoreGoogleInteractiveMediaAds": "ea5bd17829b88e307ff9ee4952e038248b8cac681eae807d27c249b23bd5ca71",
    "TradecoreGoogleMobileAds": "4000d850fc47865baa0f52e58f3b08bc25b300ba40f1d1952e5e4f6aae54e6e2",
    "TradecorePrebid": "32902281845b5dc0c142c7a9c2a728bbf81079f82a92b9db274b0ecdb6b2b2e9"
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
