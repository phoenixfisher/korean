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
    @State private var createNewList: Bool = true
    @State private var newListTitle: String = ""
    @State private var selectedSymbol: String = "list.bullet"
    
    private let availableSymbols: [String] = [
        "character.book.closed",
        "character.bubble",
        "character",
        "textformat.abc",
        "list.bullet",
        "list.number",
        "checkmark.circle",
        "bookmark",
        "pencil",
        "speaker.wave.2",
        "arrow.trianglehead.2.clockwise.rotate.90",
        "graduationcap"
    ]
    
    var body: some View {
        NavigationStack {
            List {
                NavigationLink {
                    HistoryListView()
                } label: {
                    Label("History", systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90")
                }
                
//                if !favorites.isEmpty {
                    NavigationLink {
                        FavoriteListView()
                    } label: {
                        Label("Favorites", systemImage: "heart")
                    }
//                }
                
                ForEach(userLists) { list in
                    NavigationLink {
                        UserListView(list: list)
                    } label: {
                        HStack {
                            Image(systemName: list.icon.symbol)
                            Text(list.name)
                            Text(String(list.items.count))
                                .foregroundStyle(.secondary)
                                .font(.callout)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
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
            .sheet(isPresented: $createNewList) {
                NavigationStack {
                    Form {
                        Section(header: Text("Title")) {
                            TextField("Name your list", text: $newListTitle)
                                .submitLabel(.done)
                                .autocorrectionDisabled()
                        }
                        
                        Section(header: Text("Icon")) {
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)) {
                                ForEach(availableSymbols, id: \.self) { symbol in
                                    Button {
                                        selectedSymbol = symbol
                                    } label: {
                                        Image(systemName: symbol)
                                            .padding()
                                    }
                                }
                            }
                        }
                    }
                    .safeAreaInset(edge: .bottom) {
                        VStack(spacing: 20) {
                            Button("Create") { }
                                .frame(maxWidth: .infinity, alignment: .center)
                                .buttonStyle(.glassProminent)
                                .font(.headline)
                            
                            Button("Cancel", role: .destructive) { }
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                        
                    }
                    .navigationTitle("Create New List")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        Button(role: .close) {
                            createNewList = false
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }
}

#Preview {
    ListsView()
}
