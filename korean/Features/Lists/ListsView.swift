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
                    .swipeActions {
                        Button(role: .destructive) {
                            userLists.removeAll { $0.id == list.id }
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                }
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
                    Menu {
                        Button("Edit") { }
                        
                    } label: {
                        Image(systemName: "ellipsis")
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
                    
                    userLists.append(UserList(name: title, items: []))
                    newListTitle = ""
                }
                .disabled(newListTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .keyboardShortcut(.defaultAction)
            }
        }
    }
}

#Preview {
    ListsView()
}
