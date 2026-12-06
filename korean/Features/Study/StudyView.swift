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
    @Query(sort: \StudySessionRecord.startedAt, order: .reverse) private var studySessions: [StudySessionRecord]
    @Query(sort: \UserList.sortOrder) private var userLists: [UserList]
    @Query(
        filter: #Predicate<EntryRecord> { $0.favoritedAt != nil },
        sort: \EntryRecord.favoritedAt,
        order: .reverse
    ) private var favorites: [EntryRecord]
    
    private var todaySessions: [StudySessionRecord] {
        studySessions.filter {
            $0.completedAt != nil &&
            Calendar.current.isDateInToday($0.startedAt)
        }
    }

    private var todayCardCount: Int { todaySessions.reduce(0) { $0 + $1.correctCount + $1.wrongCount } }

    private var todayAccuracy: Int {
        let correct = todaySessions.reduce(0) { $0 + $1.correctCount }
        let answered = todayCardCount
        return answered == 0 ? 0 : Int(Double(correct) / Double(answered) * 100)
    }
    
    private var favoriteList: [DictionaryEntrySummary] { favorites.map(\.summary).shuffled() }
    private var studyLists: [StudyList] {
        let favoriteList = StudyList(id: .favorites, name: "Favorites", cards: favorites.map(\.summary))
        let customLists = userLists.map { StudyList(id: .user($0.id), name: $0.name, cards: $0.items) }
        return [favoriteList] + customLists
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Progress analysis
                VStack(alignment: .leading, spacing: 8) {
                    Text("Your Progress")
                        .font(.headline)
                    
                    HStack {
                        Label("\(todayCardCount) today", systemImage: "rectangle.stack")
                        Spacer()
                        Text("\(todayAccuracy)% accuracy")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                
                // Study modes
                VStack(alignment: .leading, spacing: 8) {
                    Text("Study Modes")
                        .font(.headline)

                    HStack {
                        ForEach(StudyMode.allCases) { mode in
                            Menu {
                                Text(mode.displayName)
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
                                Image(systemName: mode.symbol)
                                    .font(.title)
                                    .padding()
                            }
                            
                            if mode != StudyMode.allCases.last {
                                Spacer()
                                Divider()
                                Spacer()
                            }
                        }
                    }
                    .padding(.vertical)
                    .frame(maxWidth: .infinity)
                }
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
