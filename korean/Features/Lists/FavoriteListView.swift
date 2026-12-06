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
    
    @Query(sort: \UserList.sortOrder) private var userLists: [UserList]
    @Query(
        filter: #Predicate<EntryRecord> { $0.favoritedAt != nil },
        sort: \EntryRecord.favoritedAt,
        order: .reverse
    ) private var favorites: [EntryRecord]
    
    @State private var editMode: EditMode = .inactive
    @State private var selectedEntryIDs: Set<Int64> = []
    @State private var confirmClear: Bool = false
    
    var body: some View {
        Group {
            if favorites.isEmpty {
                ContentUnavailableView("No Favorites", systemImage: "heart", description: Text("Entries you favorite will appear here."))
            } else {
                List(selection: $selectedEntryIDs) {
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
                            .tag(favorite.entryID)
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
                        EditButton()
                    }
                    
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            if !editMode.isEditing {
                                Button("Select", systemImage: "checkmark.circle") {
                                    selectedEntryIDs.removeAll()
                                    editMode = .active
                                }
                            } else {
                                Menu("Add to List", systemImage: "plus") {
                                    ForEach(userLists) { list in
                                        Button(list.name) {
                                            addSelectedEntries(to: list)
                                        }
                                    }
                                }
                                .disabled(selectedEntryIDs.isEmpty || userLists.isEmpty)
                            }
                            
                            Divider()
                            
                            if editMode.isEditing {
                                Button("Unfavorite", systemImage: "heart.slash", role: .destructive) {
                                    unfavoriteSelectedEntries()
                                }
                                .disabled(selectedEntryIDs.isEmpty)
                            }
                            
                            Button("Clear All", systemImage: "trash", role: .destructive) {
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
        .environment(\.editMode, $editMode)
        .onChange(of: editMode) { _, mode in
            if !mode.isEditing {
                selectedEntryIDs.removeAll()
            }
        }
    }
    
    private func addSelectedEntries(to list: UserList) {
        let selectedEntries = favorites
            .filter { selectedEntryIDs.contains($0.entryID) }
            .map(\.summary)

        var items = list.items
        let existingIDs = Set(items.map(\.id))

        items.append(
            contentsOf: selectedEntries.filter {
                !existingIDs.contains($0.id)
            }
        )

        list.items = items
        selectedEntryIDs.removeAll()
        editMode = .inactive
    }
    
    private func unfavoriteSelectedEntries() {
        for record in favorites
        where selectedEntryIDs.contains(record.entryID) {
            record.favoritedAt = nil

            if record.lastViewedAt == nil {
                modelContext.delete(record)
            }
        }

        selectedEntryIDs.removeAll()
        editMode = .inactive
    }
}

#Preview {
    NavigationStack {
        FavoriteListView()
    }
    .modelContainer(for: [EntryRecord.self, UserList.self], inMemory: true)
}
