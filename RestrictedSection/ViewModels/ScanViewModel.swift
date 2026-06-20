import Foundation
import SwiftData
import Observation

enum ScanPhase: Equatable {
    case scanning, manualEntry, loading, found, alreadyOwned, notFound, error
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
            authors: metadata.authors,
            coverURL: metadata.coverURL,
            series: seriesName.isEmpty ? nil : seriesName,
            seriesVolume: Int(seriesVolume) ?? metadata.seriesVolume,
            status: selectedStatus,
            publisher: metadata.publisher,
            publishedYear: metadata.publishedYear,
            pageCount: metadata.pageCount,
            genres: metadata.genres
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
