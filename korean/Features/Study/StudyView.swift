//
//  StudyView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/14/26.
//

import SwiftUI
import SwiftData

struct StudyView: View {
    @State private var currentMode: StudyMode?
    @Query(
        filter: #Predicate<EntryRecord> { record in
            record.favoritedAt != nil
        },
        sort: \EntryRecord.favoritedAt,
        order: .reverse
    ) private var favorites: [EntryRecord]
    
    private var favoriteCards: [DictionaryEntrySummary] {
        var list: [DictionaryEntrySummary] = []
        for favorite in favorites {
            list.append(favorite.summary)
        }
        return list
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                NavigationLink {
                    FlashcardsView(
                        session: FlashcardSession(
                            listName: "Favorites",
                            cards: favoriteCards.shuffled()
                        )
                    )
                } label: {
                    HStack {
                        Text(currentMode != nil ? "Continue Review" : "Start Studying")
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .padding(.vertical, 8)
                }
                .buttonStyle(.glassProminent)
                
                // Study modes
                VStack(alignment: .leading, spacing: 8) {
                    Text("Study Modes")
                        .font(.headline)

                    VStack(spacing: 0) {
                        ForEach(StudyMode.allCases) { mode in
                            NavigationLink {
                                StudyModeView(mode: mode)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: mode.symbol)
                                        .frame(width: 20)
                                    Text(mode.displayName)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .foregroundStyle(.tertiary)
                                }
                                .padding()
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            if mode != StudyMode.allCases.last {
                                Divider()
                                    .padding(.leading, 48)
                            }
                        }
                    }
                    .background(.background.secondary, in: RoundedRectangle(cornerRadius: 16))
                }
                
                NavigationLink {
                    StudyProgressView()
                } label: {
                    HStack {
                        Text("Your Progress")
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .padding()
                }
                .background(.background.secondary, in: RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal)
        }
        .navigationTitle("Study")
    }
}

#Preview {
    NavigationStack {
        StudyView()
    }
}
