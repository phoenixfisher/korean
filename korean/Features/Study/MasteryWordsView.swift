//
//  MasteryWordsView.swift
//  korean
//
//  Created by Phoenix Fisher on 12/7/26.
//

import SwiftUI

struct MasteryWordsView: View {
    let level: MasteryLevel
    let words: [DictionaryEntrySummary]

    var body: some View {
        List(words) { word in
            NavigationLink {
                DictionaryEntryView(summary: word)
            } label: {
                EntryNavLabelView(entry: word)
            }
        }
        .navigationTitle(level.rawValue)
        .toolbar {
            if !words.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        StudyMenu(listName: level.rawValue, cards: words)
                    } label: {
                        Image(systemName: "ellipsis")
                    }
                }
            }
        }
        .overlay {
            if words.isEmpty {
                ContentUnavailableView(
                    "No Words",
                    systemImage: "text.book.closed",
                    description: Text("No words currently have this mastery level.")
                )
            }
        }
    }
}
