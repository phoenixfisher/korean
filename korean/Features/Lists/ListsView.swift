//
//  ListsView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/14/26.
//

import SwiftUI

struct ListsView: View {
    private var history: [DictionaryEntry] = []
    private var favorites: [DictionaryEntry] = []
    
    @State private var userLists: [UserList] = []
    @State private var createNewList: Bool = false
    @State private var newListTitle: String = ""
    
    @State private var renamingList: Bool = false
    @State private var renamingListID: UUID?
    @State private var renamedListTitle: String = ""
    
    var body: some View {
        NavigationStack {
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
                            userLists.removeAll { $0.id == list.id }
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                }
                .onDelete { userLists.remove(atOffsets: $0) }
                .onMove { userLists.move(fromOffsets: $0, toOffset: $1) }
            }
            .listStyle(.plain)
            .navigationTitle("Lists")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem {
                    Button {
                        createNewList = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    EditButton()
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
                    
                    userLists.append(UserList(name: title, items: []))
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
                    
                    userLists[list].name = renamedListTitle
                    renamingListID = nil
                    renamedListTitle = ""
                }
            }
        }
    }
}

#Preview {
    ListsView()
}
