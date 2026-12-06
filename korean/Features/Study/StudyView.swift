//
//  StudyView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/14/26.
//

import SwiftUI
import SwiftData

private struct StudyList: Identifiable {
    enum ID: Hashable {
        case favorites
        case user(UUID)
    }

    let id: ID
    let name: String
    let cards: [DictionaryEntrySummary]
}

struct StudyView: View {
    // Query user lists and favorites
    @Query(sort: \UserList.sortOrder) private var userLists: [UserList]
    @Query(
        filter: #Predicate<EntryRecord> { $0.favoritedAt != nil },
        sort: \EntryRecord.favoritedAt,
        order: .reverse
    ) private var favorites: [EntryRecord]
    private var favoriteList: [DictionaryEntrySummary] { favorites.map(\.summary).shuffled() }
    
    private var studyLists: [StudyList] {
        let favoriteList = StudyList(id: .favorites, name: "Favorites", cards: favorites.map(\.summary))
        let customLists = userLists.map { StudyList(id: .user($0.id), name: $0.name, cards: $0.items) }
        return [favoriteList] + customLists
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Study modes
                VStack(alignment: .leading, spacing: 8) {
                    Text("Study Modes")
                        .font(.headline)

                    VStack(spacing: 0) {
                        ForEach(StudyMode.allCases) { mode in
                            Menu {
                                Text("Choose a list to study")
                                ForEach(studyLists) { list in
                                    NavigationLink {
                                        switch mode {
                                        case .flashcards: FlashcardsView(session: FlashcardSession(listName: list.name, cards: list.cards))
                                        default: StudyModeView()
                                        }
                                    } label: {
                                        Text(list.name)
                                    }
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: mode.symbol).frame(width: 20)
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
        .navigationBarTitleDisplayMode(.large)
        .safeAreaInset(edge: .bottom) {
            NavigationLink {
                AutomaticStudyView()
            } label: {
                Label("Quick Study", systemImage: "tornado")
                    .padding(.vertical, 10)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .buttonStyle(.glassProminent)
            .padding(.vertical)
            .padding(.horizontal, 20)
        }
    }
}

#Preview {
    NavigationStack {
        StudyView()
    }
}
