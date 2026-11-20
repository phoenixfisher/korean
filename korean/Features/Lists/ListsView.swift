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
    
    @State private var userLists: [UserCreatedList] = []
    
    var body: some View {
        NavigationStack {
            List {
                NavigationLink {
                    HistoryListView()
                } label: {
                    Label("History", systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90")
                }
                
                if !favorites.isEmpty {
                    NavigationLink {
                        FavoriteListView()
                    } label: {
                        Label("Favorites", systemImage: "heart.fill")
                    }
                }
                
                ForEach(userLists) { list in
                    NavigationLink {
                        UserListView(list: list)
                    } label: {
                        HStack {
                            Image(systemName: list.icon)
                            Text(list.name)
                            Text(String(list.items.count))
                                .foregroundStyle(.secondary)
                                .font(.callout)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .listStyle(.grouped)
            .navigationTitle("Lists")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem {
                    Button {
                        print("plus")
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                
                ToolbarSpacer(.flexible, placement: .topBarTrailing)
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        print("extra")
                    } label: {
                        Image(systemName: "ellipsis")
                    }
                }
            }
        }
    }
}

#Preview {
    ListsView()
}
