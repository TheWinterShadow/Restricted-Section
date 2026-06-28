import Foundation
import SwiftData
import Observation

enum ScanPhase: Equatable {
    case scanning, manualEntry, loading, found, alreadyOwned, notFound, error, manualBookEntry
}

@MainActor
@Observable
final class ScanViewModel {
    var phase: ScanPhase = .scanning
    var scannedISBN: String = ""
    var manualISBN: String = ""
    var foundMetadata: BookMetadata? = nil
    var ownedBook: Book? = nil
    var errorMessage: String = ""
    var selectedStatus: ReadingStatus = .unread
    var seriesName: String = ""
    var seriesVolume: String = ""

    // Manual book entry fields (used when API returns no results)
    var manualTitle: String = ""
    var manualAuthors: String = ""
    var manualSubtitle: String = ""
    var manualPublisher: String = ""
    var manualYear: String = ""
    var manualPageCount: String = ""
    var manualDescription: String = ""

    func handleScan(_ isbn: String, context: ModelContext) async {
        guard phase == .scanning else { return }
        await performLookup(isbn: isbn, context: context)
    }

    func lookupManualISBN(context: ModelContext) async {
        let isbn = manualISBN.trimmingCharacters(in: .whitespaces)
        guard !isbn.isEmpty else { return }
        await performLookup(isbn: isbn, context: context)
    }

    func beginManualEntry() {
        manualISBN = ""
        phase = .manualEntry
    }

    func addBook(context: ModelContext) {
        guard let metadata = foundMetadata else { return }
        let book = Book(
            isbn: metadata.isbn,
            title: metadata.title,
            subtitle: metadata.subtitle,
            authors: metadata.authors,
            coverURL: metadata.coverURL,
            bookDescription: metadata.bookDescription,
            series: seriesName.isEmpty ? nil : seriesName,
            seriesVolume: Int(seriesVolume) ?? metadata.seriesVolume,
            status: selectedStatus,
            publisher: metadata.publisher,
            publishedYear: metadata.publishedYear,
            pageCount: metadata.pageCount,
            genres: metadata.genres,
            metadataSource: metadata.source
        )
        context.insert(book)

        if let coverURL = metadata.coverURL {
            let isbn = metadata.isbn
            Task {
                if let path = await CoverCache.shared.download(from: coverURL, isbn: isbn) {
                    book.localCoverPath = path
                }
            }
        }

        reset()
    }

    func beginManualBookEntry() {
        phase = .manualBookEntry
    }

    func addManualBook(context: ModelContext) {
        guard !manualTitle.isEmpty else { return }
        let isbn = scannedISBN.isEmpty ? manualISBN : scannedISBN
        let authors = manualAuthors
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        let book = Book(
            isbn: isbn,
            title: manualTitle,
            subtitle: manualSubtitle.isEmpty ? nil : manualSubtitle,
            authors: authors,
            bookDescription: manualDescription.isEmpty ? nil : manualDescription,
            series: seriesName.isEmpty ? nil : seriesName,
            seriesVolume: Int(seriesVolume),
            status: selectedStatus,
            publisher: manualPublisher.isEmpty ? nil : manualPublisher,
            publishedYear: Int(manualYear),
            pageCount: Int(manualPageCount),
            metadataSource: .manual
        )
        context.insert(book)
        reset()
    }

    func reset() {
        phase = .scanning
        scannedISBN = ""
        manualISBN = ""
        foundMetadata = nil
        ownedBook = nil
        errorMessage = ""
        selectedStatus = .unread
        seriesName = ""
        seriesVolume = ""
        manualTitle = ""
        manualAuthors = ""
        manualSubtitle = ""
        manualPublisher = ""
        manualYear = ""
        manualPageCount = ""
        manualDescription = ""
    }

    // MARK: - Private

    private func performLookup(isbn: String, context: ModelContext) async {
        let descriptor = FetchDescriptor<Book>(predicate: #Predicate { $0.isbn == isbn })
        if let books = try? context.fetch(descriptor), let book = books.first {
            ownedBook = book
            phase = .alreadyOwned
            return
        }

        scannedISBN = isbn
        phase = .loading

        do {
            if let metadata = try await BookLookupService.shared.lookup(isbn: isbn) {
                foundMetadata = metadata
                seriesName = metadata.series ?? ""
                phase = .found
            } else {
                phase = .notFound
            }
        } catch {
            errorMessage = error.localizedDescription
            phase = .error
        }
    }
}
