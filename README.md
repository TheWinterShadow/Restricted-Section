# Restricted Section

> Your personal book catalog for iPhone.

[![iOS 17+](https://img.shields.io/badge/iOS-17%2B-blue?logo=apple&logoColor=white)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange?logo=swift&logoColor=white)](https://swift.org)
[![License](https://img.shields.io/github/license/TheWinterShadow/Restricted-Section)](LICENSE)
[![Docs](https://img.shields.io/badge/docs-GitHub%20Pages-blueviolet)](https://thewintershadow.github.io/Restricted-Section/)
[![Privacy](https://img.shields.io/badge/privacy-on--device%20only-brightgreen)](https://thewintershadow.github.io/Restricted-Section/privacy/)

Scan a barcode to add a book to your catalog. Scan in a store to instantly check if you already own it. Browse and filter your collection like a library — by reading status, series, or search.

---

## Features

| Feature | Description |
|---|---|
| **Scan to Add** | Point at any barcode — Google Books + Open Library fill in the metadata automatically |
| **Check Before You Buy** | Scan in a store for an instant "You own this" / "Not in your library" result |
| **Manual ISBN entry** | Type an ISBN when a barcode is damaged or won't scan |
| **Reading status** | Track Unread, Reading, Finished, or Wishlist per book |
| **Ratings & notes** | 5-star rating and freeform notes on every book |
| **Series tracking** | Group books by series, see which volumes you have |
| **On-device only** | SwiftData, no backend, no account, no cloud |

## Tech stack

- **SwiftUI + SwiftData** — iOS 17+, on-device storage
- **VisionKit** — `DataScannerViewController` for barcode scanning, no third-party dependencies
- **Google Books API** — primary ISBN lookup
- **Open Library** — fallback ISBN + cover images

## Getting started

1. Clone the repo
2. Run `xcodegen generate` from the project root
3. Open `RestrictedSection.xcodeproj` in Xcode
4. Set your team in **Signing & Capabilities**
5. Run on a real device (barcode scanning requires a camera)

> **Requires:** Xcode 16+, iOS 17+, [`xcodegen`](https://github.com/yonaskolb/XcodeGen)

## Project structure

```
RestrictedSection/
├── Models/         Book, ReadingStatus, BookMetadata
├── Services/       BookLookupService (Google Books + Open Library)
├── ViewModels/     LibraryViewModel, ScanViewModel
└── Views/
    ├── LibraryView.swift    3-column cover grid with filter + search
    ├── ScanView.swift       Camera scanner + result overlays
    ├── CheckView.swift      Ownership check (local query only)
    ├── BookDetailView.swift Status, rating, notes, series, metadata
    ├── SeriesView.swift     Books grouped by series
    └── Components/          BookCoverCard, StarRatingView, ScannerView
```

## Documentation

**[thewintershadow.github.io/Restricted-Section](https://thewintershadow.github.io/Restricted-Section/)**

Includes the [Privacy Policy](https://thewintershadow.github.io/Restricted-Section/privacy/).

## Privacy

All data is stored on-device. The only network requests made are ISBN lookups to Google Books and Open Library — no personal data is transmitted. See the full [Privacy Policy](https://thewintershadow.github.io/Restricted-Section/privacy/).

## Security

To report a vulnerability, see [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)
