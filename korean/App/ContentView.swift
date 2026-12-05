import SwiftUI

struct ContentView: View {
    private enum AppTab: Hashable {
        case search
        case study
        case lists
        case reference
    }
    
    @State private var selectedTab: AppTab = .search
    @State private var searchPath = NavigationPath()
    @FocusState private var searchFocused: Bool
    
    private var tabSelection: Binding<AppTab> {
        Binding {
            selectedTab
        } set: { newTab in
            if newTab == .search && selectedTab == .search {
                if searchPath.count > 0 {
                    searchPath = NavigationPath()
                } else {
                    searchFocused = true
                }
            }
            
            selectedTab = newTab
        }
    }
    
    var body: some View {
        TabView(selection: tabSelection) {
            Tab("Search", systemImage: "magnifyingglass", value: .search) {
                NavigationStack(path: $searchPath) {
                    SearchView(isFocused: $searchFocused)
                        .navigationDestination(for: DictionaryEntrySummary.self) { entry in
                            DictionaryEntryView(summary: entry)
                        }
                }
            }
            
            Tab("Lists", systemImage: "list.bullet", value: .lists) {
                NavigationStack {
                    ListsView()
                }
            }
            
            Tab("Study", systemImage: "chart.xyaxis.line", value: .study) {
                NavigationStack {
                    StudyView()
                }
            }
            
            Tab("References", systemImage: "books.vertical", value: .reference) {
                NavigationStack {
                    ReferencesView()
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
