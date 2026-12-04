//
//  UserListView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/19/26.
//

import SwiftUI

struct UserListView: View {
    let list: UserList
    
    var body: some View {
        List {
            Section {
                ForEach(list.items) { entry in
                    NavigationLink {
                        DictionaryEntryView(summary: entry)
                    } label: {
                        EntryNavLabelView(entry: entry)
                    }
                }
            } header: {
                HStack {
                    Label(list.name, systemImage: "list.bullet")
                    Spacer()
                    Text(String(list.items.count))
                }
            }
        }
        .listStyle(.plain)
    }
}
