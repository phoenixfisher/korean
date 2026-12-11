//
//  StudyModeView.swift
//  korean
//
//  Created by Phoenix Fisher on 12/5/26.
//

import SwiftUI

struct StudyMenu: View {
    let listName: String
    let cards: [DictionaryEntrySummary]

    var body: some View {
        Menu("Study", systemImage: "book") {
            ForEach(StudyMode.allCases) { mode in
                NavigationLink {
                    switch mode {
                    case .flashcards:
                        FlashcardStudyView(session: FlashcardSession(listName: listName, cards: cards.shuffled()))
                    default:
                        StudyModeView()
                    }
                } label: {
                    Label(mode.displayName, systemImage: mode.symbol)
                }
            }
        }
    }
}

struct StudyModeView: View {
    var body: some View {
        Text("Start Studying")
    }
}
