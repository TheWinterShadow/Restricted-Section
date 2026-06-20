import Foundation
import SwiftData

@Model
final class Book {
    var isbn: String
    var title: String
    var authors: [String]
    var coverURL: String?
    var series: String?
    var seriesVolume: Int?
    var status: ReadingStatus
    var rating: Int
    var notes: String
    var dateAdded: Date
    var publisher: String?
    var publishedYear: Int?
    var pageCount: Int?
    var genres: [String]

    init(
        isbn: String,
        title: String,
        authors: [String],
        coverURL: String? = nil,
        series: String? = nil,
        seriesVolume: Int? = nil,
        status: ReadingStatus = .unread,
        rating: Int = 0,
        notes: String = "",
        publisher: String? = nil,
        publishedYear: Int? = nil,
        pageCount: Int? = nil,
        genres: [String] = []
    ) {
        self.isbn = isbn
        self.title = title
        self.authors = authors
        self.coverURL = coverURL
        self.series = series
        self.seriesVolume = seriesVolume
        self.status = status
        self.rating = rating
        self.notes = notes
        self.dateAdded = Date()
        self.publisher = publisher
        self.publishedYear = publishedYear
        self.pageCount = pageCount
        self.genres = genres
    }

    var authorDisplay: String {
        authors.joined(separator: ", ")
    }

    var seriesDisplay: String? {
        guard let series else { return nil }
        if let vol = seriesVolume {
            return "\(series) #\(vol)"
        }
        return series
    }
}
