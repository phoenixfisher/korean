import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Search", systemImage: "magnifyingglass") {
                NavigationStack {
                    SearchView()
                }
            }
            
            Tab("Study", systemImage: "chart.xyaxis.line") {
                NavigationStack {
                    StudyView()
                }
            }
            
            Tab("Lists", systemImage: "list.bullet") {
                NavigationStack {
                    ListsView()
                }
            }
            
            Tab("Reference", systemImage: "books.vertical") {
                NavigationStack {
                    ReferenceView()
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
