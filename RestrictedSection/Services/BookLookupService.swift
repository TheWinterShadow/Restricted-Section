import Foundation

actor BookLookupService {
    static let shared = BookLookupService()

    func lookup(isbn: String) async throws -> BookMetadata? {
        if let result = try? await lookupGoogleBooks(isbn: isbn) {
            return result
        }
        return try? await lookupOpenLibrary(isbn: isbn)
    }

    // MARK: - Google Books

    private func lookupGoogleBooks(isbn: String) async throws -> BookMetadata? {
        guard let url = URL(string: "https://www.googleapis.com/books/v1/volumes?q=isbn:\(isbn)&maxResults=1") else {
            return nil
        }
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(GoogleBooksResponse.self, from: data)
        guard let info = response.items?.first?.volumeInfo else { return nil }

        var coverURL = info.imageLinks?.thumbnail
        if let c = coverURL {
            coverURL = c.replacingOccurrences(of: "http://", with: "https://")
        }

        var year: Int?
        if let dateStr = info.publishedDate {
            year = Int(dateStr.prefix(4))
        }

        return BookMetadata(
            isbn: isbn,
            title: info.title ?? "Unknown Title",
            authors: info.authors ?? [],
            coverURL: coverURL,
            series: nil,
            seriesVolume: nil,
            publisher: info.publisher,
            publishedYear: year,
            pageCount: info.pageCount,
            genres: info.categories ?? []
        )
    }

    // MARK: - Open Library

    private func lookupOpenLibrary(isbn: String) async throws -> BookMetadata? {
        guard let url = URL(string: "https://openlibrary.org/isbn/\(isbn).json") else { return nil }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }

        let book = try JSONDecoder().decode(OpenLibraryBook.self, from: data)

        var authorNames: [String] = []
        for key in (book.authors ?? []).prefix(3) {
            if let authorURL = URL(string: "https://openlibrary.org\(key.key).json"),
               let (authorData, _) = try? await URLSession.shared.data(from: authorURL),
               let author = try? JSONDecoder().decode(OpenLibraryAuthor.self, from: authorData) {
                authorNames.append(author.name)
            }
        }

        let coverURL = book.covers?.first.map { "https://covers.openlibrary.org/b/id/\($0)-L.jpg" }

        var year: Int?
        if let publishDate = book.publishDate {
            let yearRegex = try? NSRegularExpression(pattern: "\\d{4}")
            let range = NSRange(publishDate.startIndex..., in: publishDate)
            if let match = yearRegex?.firstMatch(in: publishDate, range: range),
               let r = Range(match.range, in: publishDate) {
                year = Int(publishDate[r])
            }
        }

        return BookMetadata(
            isbn: isbn,
            title: book.title ?? "Unknown Title",
            authors: authorNames,
            coverURL: coverURL,
            series: nil,
            seriesVolume: nil,
            publisher: book.publishers?.first,
            publishedYear: year,
            pageCount: book.numberOfPages,
            genres: book.subjects.map { Array($0.prefix(3)) } ?? []
        )
    }
}

// MARK: - Google Books response types

private struct GoogleBooksResponse: Codable {
    let items: [GoogleBooksItem]?
}

private struct GoogleBooksItem: Codable {
    let volumeInfo: VolumeInfo
}

private struct VolumeInfo: Codable {
    let title: String?
    let authors: [String]?
    let publisher: String?
    let publishedDate: String?
    let pageCount: Int?
    let categories: [String]?
    let imageLinks: ImageLinks?
}

private struct ImageLinks: Codable {
    let thumbnail: String?
}

// MARK: - Open Library response types

private struct OpenLibraryBook: Codable {
    let title: String?
    let authors: [AuthorKey]?
    let publishers: [String]?
    let publishDate: String?
    let numberOfPages: Int?
    let covers: [Int]?
    let subjects: [String]?

    enum CodingKeys: String, CodingKey {
        case title, authors, publishers, covers, subjects
        case publishDate = "publish_date"
        case numberOfPages = "number_of_pages"
    }
}

private struct AuthorKey: Codable {
    let key: String
}

private struct OpenLibraryAuthor: Codable {
    let name: String
}
