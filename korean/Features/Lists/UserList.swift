//
//  UserList.swift
//  korean
//
//  Created by Phoenix Fisher on 11/19/26.
//

import Foundation

struct UserList: Identifiable {
    let id = UUID()
    let name: String
    let items: [DictionaryEntry]
}
