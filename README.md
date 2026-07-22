# Tradecore SDK for iOS

Swift Package Manager distribution of the **Tradecore SDK**.

**Requirements:** iOS 15.0+

## Installation

In Xcode, open **File → Add Package Dependencies…** and enter:

```
https://github.com/TradeHouseMedia/tradecore-sdk-ios-spm.git
```

Or add it to your `Package.swift`:

```swift
.package(url: "https://github.com/TradeHouseMedia/tradecore-sdk-ios-spm.git", from: "1.3.18")
```

## Products

Add `Tradecore` plus any wrappers you use — each wrapper pulls in the core SDK and the matching partner SDK automatically.

| Product | Description |
|---|---|
| `Tradecore` | Core SDK (required) |
| `TradecoreAmazon` | Amazon Publisher Services (APS) wrapper |
| `TradecoreGoogleMobileAds` | Google Mobile Ads wrapper |
| `TradecoreGoogleInteractiveMediaAds` | Google IMA wrapper |
| `TradecorePrebid` | Prebid Mobile wrapper |
