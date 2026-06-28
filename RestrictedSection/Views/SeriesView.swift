import SwiftUI

struct SeriesView: View {
    let books: [Book]

    private var seriesGroups: [(name: String, books: [Book])] {
        let grouped = Dictionary(grouping: books.filter { $0.series != nil }) { $0.series! }
        return grouped
            .map { (name: $0.key, books: $0.value.sorted { ($0.seriesVolume ?? Int.max) < ($1.seriesVolume ?? Int.max) }) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    private var standaloneBooks: [Book] {
        books
            .filter { $0.series == nil }
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    var body: some View {
        List {
            ForEach(seriesGroups, id: \.name) { group in
                Section {
                    ForEach(group.books) { book in
                        NavigationLink(destination: BookDetailView(book: book)) {
                            seriesBookRow(book)
                        }
                    }
                } header: {
                    Text(group.name).font(.headline)
                }
            }

            if !standaloneBooks.isEmpty {
                Section("Standalone") {
                    ForEach(standaloneBooks) { book in
                        NavigationLink(destination: BookDetailView(book: book)) {
                            standaloneRow(book)
                        }
                    }
                }
            }
        }
        .navigationTitle("Series")
        .overlay {
            if seriesGroups.isEmpty && standaloneBooks.isEmpty {
                ContentUnavailableView("No Books Yet", systemImage: "books.vertical", description: Text("Add books to see them here."))
            } else if seriesGroups.isEmpty {
                ContentUnavailableView("No Series", systemImage: "books.vertical", description: Text("Books with series info will appear here. Edit a book to assign it to a series."))
            }
        }
    }

    private func seriesBookRow(_ book: Book) -> some View {
        HStack(spacing: 12) {
            CoverImage(url: book.coverURL, title: book.title, localPath: book.localCoverPath)
                .frame(width: 38, height: 57)
                .clipShape(RoundedRectangle(cornerRadius: 4))

            VStack(alignment: .leading, spacing: 3) {
                if let vol = book.seriesVolume {
                    Text("Volume \(vol)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.accentColor)
                }
                Text(book.title)
                    .font(.subheadline)
                    .lineLimit(2)
                Label(book.status.label, systemImage: book.status.systemImage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private func standaloneRow(_ book: Book) -> some View {
        HStack(spacing: 12) {
            CoverImage(url: book.coverURL, title: book.title, localPath: book.localCoverPath)
                .frame(width: 38, height: 57)
                .clipShape(RoundedRectangle(cornerRadius: 4))

            VStack(alignment: .leading, spacing: 3) {
                Text(book.title)
                    .font(.subheadline)
                    .lineLimit(2)
                Text(book.authorDisplay)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
