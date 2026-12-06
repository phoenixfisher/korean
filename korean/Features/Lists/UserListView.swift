//
//  UserListView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/19/26.
//

import SwiftUI
import SwiftData

struct UserListView: View {
    let list: UserList
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Query(sort: \UserList.sortOrder) private var userLists: [UserList]
    @Query private var records: [EntryRecord]
    
    @State private var editMode: EditMode = .inactive
    @State private var selectedEntryIDs: Set<Int64> = []
    @State private var confirmDelete = false
    @State private var confirmClear = false
    
    private var selectedEntries: [DictionaryEntrySummary] {
        list.items.filter { selectedEntryIDs.contains($0.id) }
    }

    private var otherLists: [UserList] {
        userLists.filter { $0.id != list.id }
    }

    private var allSelectedAreFavorites: Bool {
        !selectedEntries.isEmpty &&
        selectedEntries.allSatisfy { entry in
            records.first { $0.entryID == entry.id }?.favoritedAt != nil
        }
    }
    
    var body: some View {
        Group {
            if list.items.isEmpty {
                ContentUnavailableView(
                    "No Entries",
                    systemImage: "list.bullet",
                    description: Text(
                        "Add dictionary entries to this list to see them here."
                    )
                )
            } else {
                List(selection: $selectedEntryIDs) {
                    ForEach(list.items) { entry in
                        NavigationLink {
                            DictionaryEntryView(summary: entry)
                        } label: {
                            EntryNavLabelView(entry: entry)
                        }
                        .tag(entry.id)
                    }
                    .onDelete { offsets in
                        var items = list.items
                        items.remove(atOffsets: offsets)
                        list.items = items
                    }
                    .onMove { source, destination in
                        var items = list.items
                        items.move(fromOffsets: source, toOffset: destination)
                        list.items = items
                    }
                }
                .listStyle(.plain)
            }
        }
        .toolbar {
            if !list.items.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    EditButton()
                }
            }

            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    if !editMode.isEditing && !list.items.isEmpty {
                        Button("Select", systemImage: "checkmark.circle") {
                            selectedEntryIDs.removeAll()
                            editMode = .active
                        }
                    } else {
                        Button {
                            toggleSelectedFavorites()
                        } label: {
                            Label(
                                allSelectedAreFavorites ? "Unfavorite" : "Favorite",
                                systemImage: allSelectedAreFavorites ? "heart.slash" : "heart"
                            )
                        }
                        .disabled(selectedEntryIDs.isEmpty)
                        
                        Menu("Add to List", systemImage: "plus") {
                            ForEach(otherLists) { thatList in
                                Button(thatList.name) {
                                    addSelectedEntries(to: thatList)
                                }
                            }
                        }
                        .disabled(selectedEntries.isEmpty || otherLists.isEmpty)
                    }
                    
                    Divider()
                    
                    if !list.items.isEmpty {
                        Button("Clear List", systemImage: "eraser", role: .destructive) {
                            confirmClear = true
                        }
                    }
                    
                    Button("Delete List", systemImage: "trash", role: .destructive) {
                        confirmDelete = true
                    }
                } label: {
                    Image(systemName: "ellipsis")
                }
                .confirmationDialog(
                    "Delete \(list.name)?",
                    isPresented: $confirmDelete,
                    titleVisibility: .visible
                ) {
                    Button("Delete List", role: .destructive) {
                        modelContext.delete(list)
                        dismiss()
                    }
                } message: {
                    Text("The list will be deleted, but its dictionary entries will remain available.")
                }
                .confirmationDialog(
                    "Clear \(list.name)?",
                    isPresented: $confirmClear,
                    titleVisibility: .visible
                ) {
                    Button("Clear List", role: .destructive) {
                        list.items = []
                    }
                } message: {
                    Text("Every entry will be removed from this list. The dictionary entries themselves won’t be deleted.")
                }
            }
        }
        .navigationTitle(list.name)
        .navigationBarTitleDisplayMode(.large)
        .environment(\.editMode, $editMode)
        .onChange(of: editMode) { _, mode in
            if !mode.isEditing {
                selectedEntryIDs.removeAll()
            }
        }
    }
    
    private func addSelectedEntries(to list: UserList) {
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

    private func toggleSelectedFavorites() {
        let shouldFavorite = !allSelectedAreFavorites
        let now = Date.now

        for entry in selectedEntries {
            if let record = records.first(where: { $0.entryID == entry.id }) {
                if shouldFavorite {
                    record.favoritedAt = record.favoritedAt ?? now
                } else {
                    record.favoritedAt = nil

                    if record.lastViewedAt == nil {
                        modelContext.delete(record)
                    }
                }
            } else if shouldFavorite {
                let record = EntryRecord(kind: .word, summary: entry)
                record.favoritedAt = now
                modelContext.insert(record)
            }
        }

        selectedEntryIDs.removeAll()
        editMode = .inactive
    }
}
