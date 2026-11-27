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
    @State private var createNewList: Bool = false
    @State private var newListTitle: String = ""
//    @State private var selectedSymbol: String = "list.bullet"
//    @State private var selectedColor: Color = .accentColor
//    
//    private let availableSymbols: [String] = [
//        "book.closed",
//        "character",
//        "list.bullet",
//        "bookmark",
//        "pencil",
//        "graduationcap"
//    ]
//    
//    private let availableColors: [Color] = [
//        .red,
//        .orange,
//        .yellow,
//        .green,
//        .blue,
//        .indigo,
//        .purple,
//        .accentColor,
//        .gray,
//        .black
//    ]
    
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
            .alert("New list", isPresented: $createNewList) {
                TextField("Title", text: $newListTitle)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                
                Button("Cancel", role: .cancel) {
                    createNewList = false
                }
                Button("Create", role: .confirm) {

                }
            }
//            .sheet(isPresented: $createNewList) {
//                NavigationStack {
//                    VStack(spacing: 20) {
//                        Spacer(minLength: 0)
//                        
//                        TextField("Name your list", text: $newListTitle)
//                            .font(.title3)
//                            .autocorrectionDisabled()
//                            .submitLabel(.done)
//                            .padding(.horizontal)
//                            .padding(.vertical, 10)
//                            .glassEffect(.regular.interactive(), in: .capsule)
//                            .padding(.horizontal)
//                        
//                        VStack(alignment: .leading, spacing: 0) {
//                            Text("Icon").padding(.leading).foregroundStyle(.secondary)
//                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6)) {
//                                ForEach(availableSymbols, id: \.self) { symbol in
//                                    Button {
//                                        selectedSymbol = symbol
//                                    } label: {
//                                        Image(systemName: symbol)
//                                            .font(.headline)
//                                            .frame(maxWidth: .infinity)
//                                            .frame(height: 48)
//                                            .background {
//                                                if selectedSymbol == symbol { Color(.systemBackground)
//                                                }
//                                            }
//                                            .clipShape(RoundedRectangle(cornerRadius: 12))
//                                            .foregroundStyle(selectedColor)
//                                    }
//                                }
//                            }
//                        }
//                        .padding(.horizontal)
//                        
//                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5)) {
//                            ForEach(availableColors, id: \.self) { color in
//                                Button {
//                                    selectedColor = color
//                                } label: {
//                                    Circle()
//                                        .fill(color)
//                                        .frame(width: 24, height: 24)
//                                        .frame(maxWidth: .infinity)
//                                        .frame(height: 44)
//                                        .contentShape(Rectangle())
//                                        .overlay {
//                                            if selectedColor == color {
//                                                Circle()
//                                                    .fill(Color(.systemBackground))
//                                                    .frame(width: 14, height: 14)
//                                            }
//                                        }
//                                }
//                            }
//                        }
//                        .padding(.horizontal)
//                        
//                        Spacer(minLength: 0)
//                        
//                        Button {
//                            // TODO: create list
//                        } label: {
//                            Text("Create")
//                                .padding(.vertical, 10)
//                                .frame(maxWidth: .infinity)
//                        }
//                        .buttonStyle(.glassProminent)
//                        .padding(.horizontal)
//                    }
//                    .navigationTitle("Create New List")
//                    .navigationBarTitleDisplayMode(.inline)
//                    .toolbar {
//                        Button(role: .close) {
//                            createNewList = false
//                        }
//                    }
//                }
//                .presentationDetents([.medium, .large])
//                .presentationDragIndicator(.visible)
//            }
        }
    }
}

#Preview {
    ListsView()
}
