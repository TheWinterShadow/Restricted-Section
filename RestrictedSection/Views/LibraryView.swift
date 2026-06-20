import SwiftUI
import SwiftData

struct LibraryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Book.dateAdded, order: .reverse) private var allBooks: [Book]
    @State private var viewModel = LibraryViewModel()

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var displayed: [Book] {
        viewModel.filteredBooks(allBooks)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                statusFilter
                    .padding(.vertical, 8)

                Divider()

                if displayed.isEmpty {
                    EmptyLibraryView(hasBooks: !allBooks.isEmpty)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(displayed) { book in
                                NavigationLink(destination: BookDetailView(book: book)) {
                                    BookCoverCard(book: book)
                                }
                                .buttonStyle(.plain)
                                .contextMenu { contextMenu(for: book) }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Restricted Section")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: SeriesView(books: allBooks)) {
                        Label("Series", systemImage: "books.vertical")
                    }
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "Title, author, or series")
        }
    }

    private var statusFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(label: "All", isSelected: viewModel.selectedStatus == nil) {
                    viewModel.selectedStatus = nil
                }
                ForEach(ReadingStatus.allCases) { status in
                    FilterChip(
                        label: status.label,
                        systemImage: status.systemImage,
                        isSelected: viewModel.selectedStatus == status
                    ) {
                        viewModel.selectedStatus = (viewModel.selectedStatus == status) ? nil : status
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    @ViewBuilder
    private func contextMenu(for book: Book) -> some View {
        ForEach(ReadingStatus.allCases) { status in
            Button {
                book.status = status
            } label: {
                Label(status.label, systemImage: status.systemImage)
            }
        }
        Divider()
        Button(role: .destructive) {
            modelContext.delete(book)
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }
}

struct FilterChip: View {
    let label: String
    var systemImage: String? = nil
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let icon = systemImage {
                    Image(systemName: icon).font(.caption)
                }
                Text(label).font(.subheadline)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
    }
}

struct EmptyLibraryView: View {
    let hasBooks: Bool

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "books.vertical.fill")
                .font(.system(size: 64))
                .foregroundStyle(.tertiary)
            Text(hasBooks ? "No books match your filter" : "Your library is empty")
                .font(.title3.bold())
            if !hasBooks {
                Text("Tap the Add tab to scan a book's barcode and add it to your collection.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 32)
            }
        }
        .padding()
    }
}
