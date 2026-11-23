//
//  HistoryListView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/19/26.
//

import SwiftUI

struct HistoryListView: View {
    var historyEntries: [DictionaryEntry] = []
    
    var body: some View {
        NavigationStack {
            List {
                Section { } header: {
                    Text("Find words that you've already searched up here.")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(.primary)
                }
                
                Section {
                    ForEach(historyEntries) { entry in
                        
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.automatic)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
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
    HistoryListView()
}
