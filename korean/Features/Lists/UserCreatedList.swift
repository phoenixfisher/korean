//
//  UserCreatedLists.swift
//  korean
//
//  Created by Phoenix Fisher on 11/19/26.
//

struct UserCreatedList: Identifiable {
    let id: Int64
    let name: String = "Saved Word List"
    let icon: String = "bookmark"
    let items: [DictionaryEntry]
}
