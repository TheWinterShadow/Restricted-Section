import SwiftUI
import SwiftData
import VisionKit
import AVFoundation

struct ScanView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = ScanViewModel()
    @State private var cameraAuthorized: Bool? = nil

    var body: some View {
        NavigationStack {
            Group {
                switch cameraAuthorized {
                case true:
                    scanContent
                case false:
                    CameraPermissionView()
                case nil:
                    ProgressView()
                        .task { await requestCameraAccess() }
                }
            }
            .navigationTitle("Add Book")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Main scan UI

    @ViewBuilder
    private var scanContent: some View {
        ZStack {
            ScannerView { isbn in
                Task { await viewModel.handleScan(isbn, context: modelContext) }
            }
            .ignoresSafeArea()

            if viewModel.phase != .scanning {
                Color.black.opacity(0.45).ignoresSafeArea()
                    .animation(.easeIn(duration: 0.2), value: viewModel.phase)
            }

            VStack {
                Spacer()
                resultOverlay
            }
        }
    }

    @ViewBuilder
    private var resultOverlay: some View {
        switch viewModel.phase {
        case .scanning:
            scanHint
        case .manualEntry:
            manualEntryCard
        case .loading:
            loadingCard
        case .found:
            if let metadata = viewModel.foundMetadata {
                foundCard(metadata: metadata)
            }
        case .alreadyOwned:
            if let book = viewModel.ownedBook {
                alreadyOwnedCard(book: book)
            }
        case .notFound:
            notFoundCard
        case .error:
            errorCard
        case .manualBookEntry:
            manualBookEntryCard
        }
    }

    // MARK: - Overlays

    private var scanHint: some View {
        VStack(spacing: 14) {
            VStack(spacing: 10) {
                Image(systemName: "barcode.viewfinder")
                    .font(.system(size: 44))
                    .foregroundStyle(.white)
                Text("Point at a book's barcode")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            Button("Enter ISBN manually") {
                viewModel.beginManualEntry()
            }
            .font(.subheadline)
            .foregroundStyle(.white.opacity(0.8))
        }
        .padding(24)
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .padding(.bottom, 48)
    }

    private var manualEntryCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Enter ISBN")
                    .font(.headline)
                Text("Type the 10 or 13-digit ISBN from the back of the book.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            TextField("e.g. 9780747532743", text: Binding(
                get: { viewModel.manualISBN },
                set: { viewModel.manualISBN = $0 }
            ))
            .keyboardType(.numberPad)
            .textFieldStyle(.roundedBorder)
            .font(.system(.body, design: .monospaced))

            HStack {
                Button("Cancel") { viewModel.reset() }
                    .buttonStyle(.bordered)
                Spacer()
                Button("Look Up") {
                    Task { await viewModel.lookupManualISBN(context: modelContext) }
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.manualISBN.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
        .cornerRadius(20, corners: [.topLeft, .topRight])
    }

    private var loadingCard: some View {
        VStack(spacing: 14) {
            ProgressView().scaleEffect(1.4)
            Text("Looking up ISBN \(viewModel.scannedISBN)...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
        .cornerRadius(20, corners: [.topLeft, .topRight])
    }

    private func foundCard(metadata: BookMetadata) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 16) {
                    CoverImage(url: metadata.coverURL, title: metadata.title)
                        .frame(width: 72)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .shadow(radius: 4)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(metadata.title)
                            .font(.headline)
                            .lineLimit(3)
                        if !metadata.authors.isEmpty {
                            Text(metadata.authorDisplay)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        if let year = metadata.publishedYear {
                            Text(String(year))
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }

                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Status")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Picker("Status", selection: Binding(
                        get: { viewModel.selectedStatus },
                        set: { viewModel.selectedStatus = $0 }
                    )) {
                        ForEach(ReadingStatus.allCases.filter { $0 != .wishlist }) { status in
                            Label(status.label, systemImage: status.systemImage).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Series (optional)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    HStack {
                        TextField("Series name", text: Binding(
                            get: { viewModel.seriesName },
                            set: { viewModel.seriesName = $0 }
                        ))
                        .textFieldStyle(.roundedBorder)

                        TextField("#", text: Binding(
                            get: { viewModel.seriesVolume },
                            set: { viewModel.seriesVolume = $0 }
                        ))
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 56)
                        .keyboardType(.numberPad)
                    }
                }

                HStack {
                    Button("Cancel") { viewModel.reset() }
                        .buttonStyle(.bordered)
                    Spacer()
                    Button("Add to Library") { viewModel.addBook(context: modelContext) }
                        .buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
        .frame(maxHeight: 460)
        .background(.regularMaterial)
        .cornerRadius(20, corners: [.topLeft, .topRight])
    }

    private func alreadyOwnedCard(book: Book) -> some View {
        VStack(spacing: 14) {
            CoverImage(url: book.coverURL, title: book.title, localPath: book.localCoverPath)
                .frame(width: 64)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .shadow(radius: 4)
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 44))
                .foregroundStyle(.green)
            Text("Already in your library")
                .font(.headline)
            Text(book.title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Scan Another") { viewModel.reset() }
                .buttonStyle(.bordered)
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
        .cornerRadius(20, corners: [.topLeft, .topRight])
    }

    private var notFoundCard: some View {
        VStack(spacing: 14) {
            Image(systemName: "questionmark.circle")
                .font(.system(size: 44))
                .foregroundStyle(.orange)
            Text("Book not found")
                .font(.headline)
            Text("ISBN: \(viewModel.scannedISBN)")
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                Button("Scan Again") { viewModel.reset() }
                    .buttonStyle(.bordered)
                Button("Type ISBN") { viewModel.beginManualEntry() }
                    .buttonStyle(.bordered)
                Button("Add Manually") { viewModel.beginManualBookEntry() }
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
        .cornerRadius(20, corners: [.topLeft, .topRight])
    }

    private var manualBookEntryCard: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Add Book Manually")
                        .font(.headline)
                    Text("ISBN \(viewModel.scannedISBN.isEmpty ? viewModel.manualISBN : viewModel.scannedISBN)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 16) {
                    LabeledField(label: "Title *") {
                        TextField("Required", text: Binding(
                            get: { viewModel.manualTitle },
                            set: { viewModel.manualTitle = $0 }
                        ))
                        .textFieldStyle(.roundedBorder)
                    }

                    LabeledField(label: "Subtitle") {
                        TextField("Optional", text: Binding(
                            get: { viewModel.manualSubtitle },
                            set: { viewModel.manualSubtitle = $0 }
                        ))
                        .textFieldStyle(.roundedBorder)
                    }

                    LabeledField(label: "Author(s)") {
                        TextField("Comma-separated", text: Binding(
                            get: { viewModel.manualAuthors },
                            set: { viewModel.manualAuthors = $0 }
                        ))
                        .textFieldStyle(.roundedBorder)
                    }

                    HStack(spacing: 12) {
                        LabeledField(label: "Publisher") {
                            TextField("Optional", text: Binding(
                                get: { viewModel.manualPublisher },
                                set: { viewModel.manualPublisher = $0 }
                            ))
                            .textFieldStyle(.roundedBorder)
                        }

                        LabeledField(label: "Year") {
                            TextField("YYYY", text: Binding(
                                get: { viewModel.manualYear },
                                set: { viewModel.manualYear = $0 }
                            ))
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numberPad)
                            .frame(width: 72)
                        }
                    }

                    LabeledField(label: "Pages") {
                        TextField("Optional", text: Binding(
                            get: { viewModel.manualPageCount },
                            set: { viewModel.manualPageCount = $0 }
                        ))
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.numberPad)
                    }

                    LabeledField(label: "Description") {
                        ZStack(alignment: .topLeading) {
                            TextEditor(text: Binding(
                                get: { viewModel.manualDescription },
                                set: { viewModel.manualDescription = $0 }
                            ))
                            .frame(minHeight: 80)
                            .padding(4)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(.systemGray4)))
                            if viewModel.manualDescription.isEmpty {
                                Text("What's it about?")
                                    .font(.subheadline)
                                    .foregroundStyle(.tertiary)
                                    .padding(.leading, 8)
                                    .padding(.top, 12)
                                    .allowsHitTesting(false)
                            }
                        }
                    }

                    Divider()

                    LabeledField(label: "Status") {
                        Picker("Status", selection: Binding(
                            get: { viewModel.selectedStatus },
                            set: { viewModel.selectedStatus = $0 }
                        )) {
                            ForEach(ReadingStatus.allCases) { status in
                                Label(status.label, systemImage: status.systemImage).tag(status)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    LabeledField(label: "Series (optional)") {
                        HStack {
                            TextField("Series name", text: Binding(
                                get: { viewModel.seriesName },
                                set: { viewModel.seriesName = $0 }
                            ))
                            .textFieldStyle(.roundedBorder)
                            TextField("#", text: Binding(
                                get: { viewModel.seriesVolume },
                                set: { viewModel.seriesVolume = $0 }
                            ))
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 56)
                            .keyboardType(.numberPad)
                        }
                    }
                }

                HStack {
                    Button("Cancel") { viewModel.reset() }
                        .buttonStyle(.bordered)
                    Spacer()
                    Button("Add to Library") { viewModel.addManualBook(context: modelContext) }
                        .buttonStyle(.borderedProminent)
                        .disabled(viewModel.manualTitle.isEmpty)
                }
            }
            .padding()
        }
        .frame(maxHeight: 560)
        .background(.regularMaterial)
        .cornerRadius(20, corners: [.topLeft, .topRight])
    }

    private var errorCard: some View {
        VStack(spacing: 14) {
            Image(systemName: "wifi.slash")
                .font(.system(size: 44))
                .foregroundStyle(.red)
            Text("Couldn't look up book")
                .font(.headline)
            Text(viewModel.errorMessage)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Try Again") { viewModel.reset() }
                .buttonStyle(.bordered)
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
        .cornerRadius(20, corners: [.topLeft, .topRight])
    }

    // MARK: - Camera permission

    private func requestCameraAccess() async {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            cameraAuthorized = true
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            cameraAuthorized = granted
        default:
            cameraAuthorized = false
        }
    }
}
