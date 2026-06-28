import SwiftUI
import SwiftData

struct BookDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var book: Book
    @State private var showDeleteAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                heroCover
                    .frame(maxWidth: .infinity)
                    .frame(height: 260)
                    .clipped()

                VStack(alignment: .leading, spacing: 20) {
                    titleSection
                    descriptionSection
                    Divider()
                    statusAndRating
                    Divider()
                    seriesSection
                    Divider()
                    notesSection
                    Divider()
                    if hasMetadata {
                        metadataSection
                        Divider()
                    }
                    deleteButton
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Remove Book", isPresented: $showDeleteAlert) {
            Button("Remove", role: .destructive) {
                modelContext.delete(book)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Remove \"\(book.title)\" from your library?")
        }
    }

    // MARK: - Sections

    private var heroCover: some View {
        CoverImage(url: book.coverURL, title: book.title, localPath: book.localCoverPath)
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(book.title)
                .font(.title2.bold())
            if let subtitle = book.subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if !book.authorDisplay.isEmpty {
                Text(book.authorDisplay)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if let series = book.seriesDisplay {
                Text(series)
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.accentColor.opacity(0.15))
                    .foregroundStyle(Color.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            }
        }
    }

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Description")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            if let description = book.bookDescription, !description.isEmpty {
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("No description available")
                    .font(.subheadline)
                    .foregroundStyle(.tertiary)
            }
        }
    }

    private var statusAndRating: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Status")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Picker("Status", selection: $book.status) {
                    ForEach(ReadingStatus.allCases) { status in
                        Label(status.label, systemImage: status.systemImage).tag(status)
                    }
                }
                .pickerStyle(.menu)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Rating")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                StarRatingView(rating: $book.rating)
            }
        }
    }

    private var seriesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Series")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            HStack {
                TextField("Series name", text: Binding(
                    get: { book.series ?? "" },
                    set: { book.series = $0.isEmpty ? nil : $0 }
                ))
                .textFieldStyle(.roundedBorder)

                TextField("Vol.", text: Binding(
                    get: { book.seriesVolume.map(String.init) ?? "" },
                    set: { book.seriesVolume = Int($0) }
                ))
                .textFieldStyle(.roundedBorder)
                .frame(width: 60)
                .keyboardType(.numberPad)
            }
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            ZStack(alignment: .topLeading) {
                TextEditor(text: $book.notes)
                    .frame(minHeight: 100)
                    .padding(4)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.systemGray4))
                    )
                if book.notes.isEmpty {
                    Text("Thoughts, quotes, notes...")
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                        .padding(.leading, 8)
                        .padding(.top, 12)
                        .allowsHitTesting(false)
                }
            }
        }
    }

    private var hasMetadata: Bool {
        book.publisher != nil || book.publishedYear != nil || book.pageCount != nil || book.metadataSource != nil
    }

    private var metadataItems: [(String, String)] {
        var items: [(String, String)] = []
        if let pub = book.publisher { items.append(("Publisher", pub)) }
        if let year = book.publishedYear { items.append(("Year", String(year))) }
        if let pages = book.pageCount { items.append(("Pages", "\(pages)")) }
        items.append(("ISBN", book.isbn))
        items.append(("Added", book.dateAdded.formatted(date: .abbreviated, time: .omitted)))
        if let source = book.metadataSource { items.append(("Source", source.rawValue)) }
        return items
    }

    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Details")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible())],
                alignment: .leading,
                spacing: 10
            ) {
                ForEach(metadataItems, id: \.0) { label, value in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(label)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                        Text(value)
                            .font(.caption)
                    }
                }
            }
        }
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            showDeleteAlert = true
        } label: {
            Label("Remove from Library", systemImage: "trash")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
    }
}
