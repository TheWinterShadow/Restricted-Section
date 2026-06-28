import Foundation

enum MetadataSource: String, Codable, CaseIterable {
    case googleBooks = "Google Books"
    case openLibrary = "Open Library"
    case manual = "Manual"
}

struct BookMetadata: Identifiable {
    let isbn: String
    let title: String
    let subtitle: String?
    let authors: [String]
    let coverURL: String?
    let bookDescription: String?
    let series: String?
    let seriesVolume: Int?
    let publisher: String?
    let publishedYear: Int?
    let pageCount: Int?
    let genres: [String]
    let source: MetadataSource

    var id: String { isbn }

    var authorDisplay: String {
        authors.joined(separator: ", ")
    }

    var displayTitle: String {
        guard let subtitle, !subtitle.isEmpty else { return title }
        return "\(title): \(subtitle)"
    }
}
