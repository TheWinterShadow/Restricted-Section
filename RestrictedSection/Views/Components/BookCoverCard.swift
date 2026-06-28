import SwiftUI

struct BookCoverCard: View {
    let book: Book

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            CoverImage(url: book.coverURL, title: book.title, localPath: book.localCoverPath)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)

            Text(book.title)
                .font(.caption.weight(.medium))
                .lineLimit(2)
                .foregroundStyle(.primary)

            if let series = book.seriesDisplay {
                Text(series)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }
}

struct CoverImage: View {
    let url: String?
    let title: String
    var localPath: String? = nil

    var body: some View {
        if let path = localPath, let uiImage = UIImage(contentsOfFile: path) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .aspectRatio(2.0 / 3.0, contentMode: .fit)
        } else if let urlString = url, let imageURL = URL(string: urlString) {
            AsyncImage(url: imageURL) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                default:
                    PlaceholderCover(title: title)
                }
            }
            .aspectRatio(2.0 / 3.0, contentMode: .fit)
        } else {
            PlaceholderCover(title: title)
        }
    }
}

struct PlaceholderCover: View {
    let title: String

    private let gradient = LinearGradient(
        colors: [Color(red: 0.35, green: 0.2, blue: 0.1), Color(red: 0.55, green: 0.35, blue: 0.15)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    var body: some View {
        ZStack {
            gradient
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(8)
        }
        .aspectRatio(2.0 / 3.0, contentMode: .fit)
    }
}
