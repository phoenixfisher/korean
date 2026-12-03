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
        filter: #Predicate<EntryRecord> { record in
            record.favoritedAt != nil
        },
        sort: \EntryRecord.favoritedAt,
        order: .reverse
    ) private var favorites: [EntryRecord]
    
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
                            NavigationLink {
                                DictionaryEntryView(summary: favorite.summary)
                            } label: {
                                EntryNavLabelView(entry: favorite.summary)
                            }
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                let record = favorites[index]
                                record.favoritedAt = nil
                                
                                if record.lastViewedAt == nil {
                                    modelContext.delete(record)
                                }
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
                                for record in favorites {
                                    record.favoritedAt = nil
                                    
                                    if record.lastViewedAt == nil {
                                        modelContext.delete(record)
                                    }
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
    NavigationStack {
        FavoriteListView()
    }
    .modelContainer(for: EntryRecord.self, inMemory: true)
}
