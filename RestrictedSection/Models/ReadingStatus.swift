import Foundation

enum ReadingStatus: String, Codable, CaseIterable, Identifiable {
    case unread = "Unread"
    case reading = "Reading"
    case finished = "Finished"
    case wishlist = "Wishlist"

    var id: String { rawValue }
    var label: String { rawValue }

    var systemImage: String {
        switch self {
        case .unread: return "book.closed"
        case .reading: return "book"
        case .finished: return "checkmark.circle.fill"
        case .wishlist: return "heart.fill"
        }
    }
}
