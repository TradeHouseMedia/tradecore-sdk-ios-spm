// swift-tools-version: 6.1
import PackageDescription

enum Framework: String, CaseIterable {
    case tradecore = "Tradecore"
    case tradecoreAmazon = "TradecoreAmazon"
    case tradecoreGoogleInteractiveMediaAds = "TradecoreGoogleInteractiveMediaAds"
    case tradecoreGoogleMobileAds = "TradecoreGoogleMobileAds"
    case tradecorePrebid = "TradecorePrebid"
}

let VERSION = "0.0.1"
let CHECKSUMS: [String: String] = [
    "Tradecore": "fc41ceab36a6d916af978493d6c7051f0aecc44bd766e0b01919b35af01d37f6",
    "TradecoreAmazon": "de45611e70e6a5fc517ca657cc1d8a678e280297cd08dee306e2fc9644a9aa2c",
    "TradecoreGoogleInteractiveMediaAds": "b3d43b671eda3a69e550d6c8822c1ef2bfcf5af085d0a9221ac64c308b7eff66",
    "TradecoreGoogleMobileAds": "e3880ded00951943ffc8af71b42a37f167036aa1b06ce63843501c7175920934",
    "TradecorePrebid": "c9ef0912bf341acfbc331e91d0e996d12005fcabfa3a991c3979b5148310ec7b"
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
