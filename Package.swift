// swift-tools-version: 6.1
import PackageDescription

enum Framework: String, CaseIterable {
    case tradecore = "Tradecore"
    case tradecoreAmazon = "TradecoreAmazon"
    case tradecoreGoogleInteractiveMediaAds = "TradecoreGoogleInteractiveMediaAds"
    case tradecoreGoogleMobileAds = "TradecoreGoogleMobileAds"
    case tradecorePrebid = "TradecorePrebid"
}

let VERSION = "1.3.18"
let CHECKSUMS: [String: String] = [
    "Tradecore": "b21ccfa9cc9503c243a2180d966763051893e4e956d51d92ff1a5970673a3a60",
    "TradecoreAmazon": "4777e6968d9309fc4b1ff02a4b51f5bb08bef158d1f45b1d19bafef520882fc5",
    "TradecoreGoogleInteractiveMediaAds": "7f86512fbc3379b93cfd5749d1656fe2cbac624895948226af22716e3a485f73",
    "TradecoreGoogleMobileAds": "93afe1506ef8f9dbe2567b3cac807eb89fe41c7306a44a354970f6095907d19e",
    "TradecorePrebid": "411c2e01508b649445ede03798ce0f7c1d9f91e52a977d671cf0868b51efcc7a"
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
