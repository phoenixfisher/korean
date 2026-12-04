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
    
    @State private var confirmDelete = false
    @State private var confirmClear = false
    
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
                List {
                    ForEach(list.items) { entry in
                        NavigationLink {
                            DictionaryEntryView(summary: entry)
                        } label: {
                            EntryNavLabelView(entry: entry)
                        }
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
                    Divider()
                    
                    if !list.items.isEmpty {
                        Button("Clear List", systemImage: "eraser", role: .destructive) {
                            confirmClear = true
                        }
                        .disabled(list.items.isEmpty)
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
    }
}
