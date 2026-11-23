//
//  FavoriteListView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/19/26.
//

import SwiftUI

struct FavoriteListView: View {
    var favorites: [DictionaryEntry] = []
    
    var body: some View {
        NavigationStack {
            List {
                Section { } header: {
                    Text("Find all the entries you've marked as a favorite here.")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(.primary)
                }
                
                Section {
                    ForEach(favorites) { entry in
                        EntryNavLabelView(entry: entry)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Favorites")
            .navigationBarTitleDisplayMode(.automatic)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { } label: {
                        Image(systemName: "plus")
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Share") { }
                        Button("Edit") { }
                        Button("Clear", role: .destructive) { }
                    } label: {
                        Image(systemName: "ellipsis")
                    }
                }
            }
        }
    }
}

#Preview {
    FavoriteListView()
}
