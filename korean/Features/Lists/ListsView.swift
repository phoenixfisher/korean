//
//  ListsView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/14/26.
//

import SwiftUI
import SwiftData

struct ListsView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \UserList.sortOrder)
    private var userLists: [UserList]
    
    @State private var createNewList: Bool = false
    @State private var newListTitle: String = ""
    
    @State private var renamingList: Bool = false
    @State private var renamingListID: UUID?
    @State private var renamedListTitle: String = ""
    
    var body: some View {
        List {
            NavigationLink {
                HistoryListView()
            } label: {
                Label("History", systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90")
            }
            
            NavigationLink {
                FavoriteListView()
            } label: {
                Label("Favorites", systemImage: "heart")
            }
            
            ForEach(userLists) { list in
                NavigationLink {
                    UserListView(list: list)
                } label: {
                    Label(list.name, systemImage: "list.bullet")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contextMenu {
                    Button {
                        renamingListID = list.id
                        renamedListTitle = list.name
                        renamingList = true
                    } label: {
                        Label("Rename", systemImage: "pencil")
                    }
                }
                .swipeActions {
                    Button(role: .destructive) {
                        modelContext.delete(list)
                    } label: {
                        Image(systemName: "trash")
                    }
                }
            }
            .onDelete { offsets in
                for offset in offsets {
                    modelContext.delete(userLists[offset])
                }
            }
            .onMove { source, destination in
                var reorderedLists = userLists
                reorderedLists.move(fromOffsets: source, toOffset: destination)
                
                for (index, list) in reorderedLists.enumerated() {
                    list.sortOrder = index
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("Lists")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !userLists.isEmpty {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    createNewList = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .alert("New list", isPresented: $createNewList) {
            TextField("Title", text: $newListTitle)
                .autocorrectionDisabled()
                .submitLabel(.done)
            
            Button("Cancel", role: .cancel) {
                newListTitle = ""
            }
            
            Button("Create", role: .confirm) {
                let title = newListTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                
                guard !title.isEmpty else { return }

                let nextOrder = (userLists.map(\.sortOrder).max() ?? -1) + 1
                let list = UserList(name: title, sortOrder: nextOrder)

                modelContext.insert(list)
                newListTitle = ""
            }
            .disabled(newListTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .keyboardShortcut(.defaultAction)
        }
        .alert("Rename list", isPresented: $renamingList) {
            TextField("List name", text: $renamedListTitle)
            
            Button("Cancel", role: .cancel) {
                renamedListTitle = ""
            }
            
            Button("Rename") {
                let title = renamedListTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                
                guard !title.isEmpty, let list = userLists.firstIndex(where: { $0.id == renamingListID }) else { return }
                
                userLists[list].name = title
                renamingListID = nil
                renamedListTitle = ""
            }
        }
    }
}

#Preview {
    ListsView()
        .modelContainer(for: [EntryRecord.self, UserList.self])
}
