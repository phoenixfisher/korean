import SwiftUI

struct ContentView: View {
    private enum AppTab: Hashable {
        case search
        case study
        case lists
        case reference
    }
    
    @State private var deepLinkFailure = false
    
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
        .onOpenURL { url in
            Task {
                await openDeepLink(url)
            }
        }
        .alert("Deeplink Error", isPresented: $deepLinkFailure) {
            Button(role: .confirm) {
                deepLinkFailure = false
            }
        } message: {
            Text("There was an error opening your word. Please use the search feature instead.")
        }
    }
    
    private func openDeepLink(_ url: URL) async {
        guard url.scheme == "korean" else { return }

        switch url.host {
        case "search":
            selectedTab = .search
            searchPath = NavigationPath()
            searchFocused = true

        case "entry":
            guard
                let idText = url.pathComponents.dropFirst().first,
                let entryID = Int64(idText)
            else {
                return
            }

            do {
                let entry = try await DictionaryStore().entry(id: entryID)
                let summary = DictionaryEntrySummary(
                    id: entry.id,
                    title: entry.lemma,
                    subtext: entry.senses.compactMap(\.englishLemma).first
                )

                selectedTab = .search
                searchPath = NavigationPath()
                searchPath.append(summary)
            } catch {
                deepLinkFailure = true
            }

        default:
            return
        }
    }
}

#Preview {
    ContentView()
}
