import Foundation

struct BookMetadata: Identifiable {
    let isbn: String
    let title: String
    let authors: [String]
    let coverURL: String?
    let series: String?
    let seriesVolume: Int?
    let publisher: String?
    let publishedYear: Int?
    let pageCount: Int?
    let genres: [String]

    var id: String { isbn }

    var authorDisplay: String {
        authors.joined(separator: ", ")
    }
}
