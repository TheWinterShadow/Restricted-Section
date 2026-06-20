import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            LibraryView()
                .tabItem { Label("Library", systemImage: "books.vertical.fill") }
            ScanView()
                .tabItem { Label("Add", systemImage: "barcode.viewfinder") }
            CheckView()
                .tabItem { Label("Check", systemImage: "magnifyingglass") }
        }
    }
}
