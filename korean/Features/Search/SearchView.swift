//
//  SearchView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/14/26.
//

import SwiftUI

struct SearchView: View {
    var isFocused: FocusState<Bool>.Binding
    
    @State private var searchText = ""
    @State private var results: [DictionaryEntrySummary] = []
    @State private var errorMessage: String?
    @State private var isSearching = false

    private let dictionary = DictionaryStore()

    var body: some View {
        ZStack {
            Group {
                if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    ZStack {
                        Text("Beta")
                            .font(.system(size: 90, weight: .bold))
                            .opacity(0.05)
                            .italic()
                        
                        VStack(spacing: -6) {
                            Text("The")
                                .font(.caption2)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Text("Korean")
                                .font(.title)
                            
                            Text("App")
                                .font(.caption2)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                        .fontWeight(.bold)
                        .foregroundStyle(Color.accent)
                        .fixedSize(horizontal: true, vertical: false)
                    }
                } else if isSearching {
                    ProgressView("Searching…")
                } else if let errorMessage {
                    ContentUnavailableView(
                        "Dictionary Unavailable",
                        systemImage: "exclamationmark.triangle",
                        description: Text(errorMessage)
                    )
                } else if results.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                } else {
                    // Dictionary result list
                    List(results) { entry in
                        NavigationLink(value: entry) {
                            EntryNavLabelView(entry: entry)
                        }
                    }
                    .listStyle(.plain)
                }
            }
        }
        .frame(maxHeight: .infinity)
        .safeAreaInset(edge: .top, spacing: 0) {
            GlassSearchBar(text: $searchText, placeholder: "Search Korean or English", isFocused: isFocused)
                .padding(.horizontal)
        }
        .task(id: searchText) {
            await search()
        }
    }

    private func search() async {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            results = []
            errorMessage = nil
            isSearching = false
            return
        }

        isSearching = true
        errorMessage = nil

        do {
            let newResults = try await dictionary.search(for: query)
            try Task.checkCancellation()
            results = newResults
            isSearching = false
        } catch is CancellationError {
            return
        } catch {
            results = []
            errorMessage = error.localizedDescription
            isSearching = false
        }
    }
}

#Preview {
    @Previewable @FocusState var isFocused: Bool

    NavigationStack {
        SearchView(isFocused: $isFocused)
            .navigationDestination(for: DictionaryEntrySummary.self) { entry in
                DictionaryEntryView(summary: entry)
            }
    }
}
