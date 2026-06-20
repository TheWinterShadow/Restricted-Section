import Foundation
import Observation

@Observable
final class LibraryViewModel {
    var searchText: String = ""
    var selectedStatus: ReadingStatus? = nil

    func filteredBooks(_ books: [Book]) -> [Book] {
        books.filter { book in
            let matchesStatus = selectedStatus == nil || book.status == selectedStatus
            let matchesSearch = searchText.isEmpty
                || book.title.localizedCaseInsensitiveContains(searchText)
                || book.authorDisplay.localizedCaseInsensitiveContains(searchText)
                || (book.series?.localizedCaseInsensitiveContains(searchText) ?? false)
            return matchesStatus && matchesSearch
        }
    }
}
