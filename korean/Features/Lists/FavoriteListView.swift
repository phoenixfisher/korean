//
//  FavoriteListView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/19/26.
//

import SwiftUI
import SwiftData

struct FavoriteListView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(
        sort: \Favorite.addedAt,
        order: .reverse
    )
    
    private var favorites: [Favorite]
    
    @State private var confirmClear: Bool = false
    
    var body: some View {
        Group {
            if favorites.isEmpty {
                ContentUnavailableView("No Favorites", systemImage: "heart", description: Text("Entries you favorite will appear here."))
            } else {
                List {
                    Section { } header: {
                        Text("Find all the entries you've marked as a favorite here.")
                    }
                    
                    Section {
                        ForEach(favorites) { favorite in
                            let summary = DictionaryEntrySummary(
                                id: favorite.entryID,
                                lemma:favorite.lemma,
                                englishLemma: favorite.englishLemma.isEmpty ? nil : favorite.englishLemma
                            )
                            
                            NavigationLink {
                                DictionaryEntryView(summary: summary)
                            } label: {
                                EntryNavLabelView(entry: summary)
                            }
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                modelContext.delete(favorites[index])
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
//                            Button("Share") { }
//                            Button("Edit") { }
                            Button("Clear", role: .destructive) {
                                confirmClear = true
                            }
                            .disabled(favorites.isEmpty)
                        } label: {
                            Image(systemName: "ellipsis")
                        }
                        .confirmationDialog(
                            "Clear all favorites?",
                            isPresented: $confirmClear,
                            titleVisibility: .visible
                        ) {
                            Button("Clear All Favorites", role: .destructive) {
                                for favorite in favorites {
                                    modelContext.delete(favorite)
                                }
                            }
                        } message: {
                            Text("This action will remove every entry from your favorites and cannot be undone.")
                        }
                    }
                }
            }
        }
        .navigationTitle("Favorites")
        .navigationBarTitleDisplayMode(.automatic)
    }
}

#Preview {
    FavoriteListView()
        .modelContainer(for: Favorite.self, inMemory: true)
}
