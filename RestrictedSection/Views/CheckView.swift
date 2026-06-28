import SwiftUI
import SwiftData
import VisionKit
import AVFoundation

struct CheckView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var phase: CheckPhase = .scanning
    @State private var checkedBook: Book? = nil
    @State private var dismissTask: Task<Void, Never>? = nil
    @State private var cameraAuthorized: Bool? = nil

    enum CheckPhase { case scanning, owned, notOwned }

    var body: some View {
        NavigationStack {
            Group {
                switch cameraAuthorized {
                case true:
                    checkContent
                case false:
                    CameraPermissionView()
                case nil:
                    ProgressView()
                        .task { await requestCameraAccess() }
                }
            }
            .navigationTitle("Check Book")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Check UI

    @ViewBuilder
    private var checkContent: some View {
        ZStack {
            if phase == .scanning {
                ScannerView { isbn in checkISBN(isbn) }
                    .ignoresSafeArea()
            } else {
                Color(uiColor: .systemBackground).ignoresSafeArea()
            }

            VStack {
                Spacer()
                switch phase {
                case .scanning: scanHint
                case .owned: ownedResult
                case .notOwned: notOwnedResult
                }
            }
        }
    }

    private var scanHint: some View {
        VStack(spacing: 10) {
            Image(systemName: "barcode.viewfinder")
                .font(.system(size: 44))
                .foregroundStyle(.white)
            Text("Scan a book to check if you own it")
                .font(.headline)
                .foregroundStyle(.white)
        }
        .padding(24)
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .padding(.bottom, 48)
    }

    private var ownedResult: some View {
        VStack(spacing: 20) {
            if let book = checkedBook {
                CoverImage(url: book.coverURL, title: book.title, localPath: book.localCoverPath)
                    .frame(width: 90)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .shadow(radius: 6)
            }

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.green)

            VStack(spacing: 6) {
                Text("You own this")
                    .font(.title2.bold())
                if let book = checkedBook {
                    Text(book.title)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    if let series = book.seriesDisplay {
                        Text(series)
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    Label(book.status.label, systemImage: book.status.systemImage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Button("Scan Another") { reset() }
                .buttonStyle(.borderedProminent)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }

    private var notOwnedResult: some View {
        VStack(spacing: 20) {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.red)

            Text("Not in your library")
                .font(.title2.bold())

            Button("Scan Another") { reset() }
                .buttonStyle(.borderedProminent)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Logic

    private func checkISBN(_ isbn: String) {
        let descriptor = FetchDescriptor<Book>(predicate: #Predicate { $0.isbn == isbn })
        if let books = try? modelContext.fetch(descriptor), let book = books.first {
            checkedBook = book
            phase = .owned
        } else {
            checkedBook = nil
            phase = .notOwned
        }
        scheduleDismiss()
    }

    private func scheduleDismiss() {
        dismissTask?.cancel()
        dismissTask = Task {
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled else { return }
            reset()
        }
    }

    private func reset() {
        dismissTask?.cancel()
        checkedBook = nil
        phase = .scanning
    }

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
