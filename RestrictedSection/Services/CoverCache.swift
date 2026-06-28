import Foundation

actor CoverCache {
    static let shared = CoverCache()

    private var coversDirectory: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("covers", isDirectory: true)
    }

    func download(from urlString: String, isbn: String) async -> String? {
        guard let url = URL(string: urlString),
              let (data, response) = try? await URLSession.shared.data(from: url),
              (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }

        let dir = coversDirectory
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let fileURL = dir.appendingPathComponent("\(isbn).jpg")
        guard (try? data.write(to: fileURL)) != nil else { return nil }
        return fileURL.path
    }

    func localPath(for isbn: String) -> String? {
        let fileURL = coversDirectory.appendingPathComponent("\(isbn).jpg")
        return FileManager.default.fileExists(atPath: fileURL.path) ? fileURL.path : nil
    }
}
