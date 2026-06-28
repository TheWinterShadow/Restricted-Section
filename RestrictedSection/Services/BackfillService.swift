import Foundation
import SwiftData

@ModelActor
actor BackfillService {
    // Bump this string when a new migration is needed.
    private static let currentMigration = "v2_description_subtitle_covers"
    private static let migrationKey = "restrictedSection.completedMigration"

    func runIfNeeded() async {
        guard UserDefaults.standard.string(forKey: Self.migrationKey) != Self.currentMigration else {
            return
        }

        let books = (try? modelContext.fetch(FetchDescriptor<Book>())) ?? []
        for book in books {
            await backfill(book)
        }

        try? modelContext.save()
        UserDefaults.standard.set(Self.currentMigration, forKey: Self.migrationKey)
    }

    private func backfill(_ book: Book) async {
        let needsMetadata = book.bookDescription == nil || book.subtitle == nil

        if needsMetadata, let metadata = try? await BookLookupService.shared.lookup(isbn: book.isbn) {
            if book.bookDescription == nil {
                book.bookDescription = metadata.bookDescription
            }
            if book.subtitle == nil {
                book.subtitle = metadata.subtitle
            }
            // Avoid hammering the API across many books.
            try? await Task.sleep(for: .milliseconds(300))
        }

        if let coverURL = book.coverURL, book.localCoverPath == nil {
            if let path = await CoverCache.shared.download(from: coverURL, isbn: book.isbn) {
                book.localCoverPath = path
            }
        }
    }
}
