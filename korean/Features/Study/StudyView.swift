//
//  StudyView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/14/26.
//

import SwiftUI
import SwiftData
import Charts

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
    @Query(sort: \StudyReviewRecord.reviewedAt)
    private var studyReviews: [StudyReviewRecord]
    
    @Query(
        filter: #Predicate<EntryRecord> { $0.favoritedAt != nil },
        sort: \EntryRecord.favoritedAt,
        order: .reverse
    ) private var favorites: [EntryRecord]
    
    @State private var showMasteryExplanation: Bool = false
    @State private var selectedLevel: MasteryLevel?
    
    private var studyLists: [StudyList] {
        let favoriteList = StudyList(id: .favorites, name: "Favorites", cards: favorites.map(\.summary))
        let customLists = userLists.map { StudyList(id: .user($0.id), name: $0.name, cards: $0.items) }
        return [favoriteList] + customLists
    }
    
    // Mastery helpers
    private var masteryWords: [MasteryLevel: [DictionaryEntrySummary]] {
        let words = favorites.map(\.summary)
            + userLists.flatMap(\.items)

        let uniqueWords = Dictionary(
            words.map { ($0.id, $0) },
            uniquingKeysWith: { first, _ in first }
        ).values

        return Dictionary(grouping: uniqueWords) { word in
            MasteryCalculator.level(
                for: word.id,
                direction: .koreanToMeaning,
                from: studyReviews
            )
        }
    }

    private var masteryCounts: [MasteryLevel: Int] {
        masteryWords.mapValues(\.count)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Progress analysis
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Mastery")
                            .font(.title2.bold())

                        Spacer()

                        Button {
                            showMasteryExplanation = true
                        } label: {
                            Image(systemName: "info.circle")
                        }
                        .accessibilityLabel("How mastery is calculated")
                    }
                    
                    Text("Recall strength based on successful reviews over time")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Chart(MasteryLevel.allCases, id: \.self) { level in
                        let count = masteryCounts[level, default: 0]
                        
                        BarMark(
                            x: .value("Level", level.rawValue),
                            y: .value("Words", count)
                        )
                        .foregroundStyle(level.color)
                        .cornerRadius(5)
                        .annotation(position: .top) {
                            Text(count, format: .number)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .chartXAxis { AxisMarks { AxisValueLabel().font(.caption2) } }
                    .chartYAxis(.hidden)
                    .frame(height: 190)
                    .chartOverlay { proxy in
                        GeometryReader { geometry in
                            Rectangle()
                                .fill(.clear)
                                .contentShape(Rectangle())
                                .gesture(
                                    SpatialTapGesture()
                                        .onEnded { value in
                                            let plotFrame = geometry[proxy.plotAreaFrame]

                                            guard plotFrame.contains(value.location) else {
                                                return
                                            }

                                            let xPosition = value.location.x - plotFrame.minX

                                            guard
                                                let name: String = proxy.value(atX: xPosition),
                                                let level = MasteryLevel(rawValue: name)
                                            else {
                                                return
                                            }

                                            selectedLevel = level
                                        }
                                )
                        }
                    }
                }
                .padding(.vertical, 8)
                
                // Study modes
                VStack(alignment: .leading, spacing: 8) {
                    Text("Study Modes")
                        .font(.title2.bold())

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
        .navigationDestination(item: $selectedLevel) { level in
            MasteryWordsView(
                level: level,
                words: masteryWords[level, default: []]
            )
        }
        .fullScreenCover(isPresented: $showMasteryExplanation) {
            NavigationStack {
                MasteryExplanationView()
                    .interactiveDismissDisabled()
                    .toolbar {
                        ToolbarItem {
                            Button(role: .close) {
                                showMasteryExplanation = false
                            }
                        }
                    }
            }
        }
    }
}

#Preview {
    NavigationStack {
        StudyView()
    }
}
