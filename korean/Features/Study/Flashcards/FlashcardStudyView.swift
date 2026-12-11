//
//  FlashcardStudyView.swift
//  korean
//
//  Created by Phoenix Fisher on 12/5/26.
//

import SwiftUI
import SwiftData

struct FlashcardStudyView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var recordedReviews: [StudyReviewRecord] = []
    @State private var studySession: StudySession?
    @State private var flashcardSession: FlashcardSession
    @State private var studyCards: [StudyCard]
    @State private var showsMeaningFirst = false

    private let swipeThreshold: CGFloat = 120
    private let dismissalDistance: CGFloat = 700
    private let dismissalDuration = 0.32
    
    init(session: FlashcardSession) {
        _flashcardSession = State(initialValue: session)

        let cards = session.cards.enumerated().map { index, entry in
            StudyCard(entry: entry, order: index, phase: index == 0 ? .active : .queued)
        }

        _studyCards = State(initialValue: cards)
    }

    private var activeCardIndex: Int? {
        studyCards.firstIndex { $0.phase == .active }
    }

    private var activeDragWidth: CGFloat {
        guard let activeCardIndex else { return 0 }
        return studyCards[activeCardIndex].offset.width
    }

    private var isPastSwipeThreshold: Bool {
        abs(activeDragWidth) >= swipeThreshold
    }

    private var canUndo: Bool {
        flashcardSession.canUndo &&
        !studyCards.contains { $0.phase == .dismissing }
    }

    private var currentCardNumber: Int {
        min(
            flashcardSession.currentIndex + 1,
            flashcardSession.cards.count
        )
    }

    var body: some View {
        VStack {
            if flashcardSession.cards.isEmpty {
                ContentUnavailableView(
                    "No Cards",
                    systemImage: "rectangle.on.rectangle",
                    description: Text(
                        "Add some entries to this list before studying."
                    )
                )
            } else if studyCards.isEmpty {
                completionView
            } else {
                VStack(spacing: 24) {
                    FlashcardProgressView(
                        currentCardNumber: currentCardNumber,
                        totalCardCount: flashcardSession.cards.count,
                        progress: flashcardSession.progress,
                        wrongProgress: Double(
                            flashcardSession.wrongCount
                        ) / Double(flashcardSession.cards.count)
                    )

                    FlashcardDeckView(
                        cards: $studyCards,
                        swipeThreshold: swipeThreshold,
                        showsMeaningFirst: showsMeaningFirst,
                        onAnswer: submitAnswer
                    )

                    FlashcardControlsView(
                        canUndo: canUndo,
                        canAnswer: activeCardIndex != nil,
                        dragWidth: activeDragWidth,
                        swipeThreshold: swipeThreshold,
                        onUndo: undoAnswer,
                        onWrong: {
                            submitActiveAnswer(.wrong)
                        },
                        onCorrect: {
                            submitActiveAnswer(.correct)
                        },
                        onRestart: restartSession
                    )
                }
                .padding([.horizontal, .bottom])
            }
        }
        .navigationTitle(flashcardSession.listName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
        .toolbar {
            Menu {
                Button(showsMeaningFirst ? "Korean" : "English", systemImage: "arrow.up.arrow.down") {
                    showsMeaningFirst.toggle()
                }
                Button("Reshuffle", systemImage: "shuffle", action: reshuffle)
                Button("Restart", systemImage: "arrow.counterclockwise", action: restartSession)
            } label: {
                Image(systemName: "ellipsis")
            }
            .menuActionDismissBehavior(.disabled)
        }
        .sensoryFeedback(
            .impact(weight: .medium),
            trigger: isPastSwipeThreshold
        ) { oldValue, newValue in
            !oldValue && newValue
        }
        .onAppear {
            startSessionIfNeeded()
        }
    }

    private var completionView: some View {
        VStack(spacing: 8) {
            Text("Session Complete")
                .font(.title)
                .fontWeight(.bold)

            Text("\(flashcardSession.correctCount) correct")
            Text("\(flashcardSession.wrongCount) to review")
        }
    }

    private func submitActiveAnswer(
        _ answer: FlashcardSession.Answer
    ) {
        let direction: CGSize

        switch answer {
        case .correct:
            direction = CGSize(width: dismissalDistance, height: 0)
        case .wrong:
            direction = CGSize(width: -dismissalDistance, height: 0)
        }

        guard let activeCardIndex else { return }

        submitAnswer(
            cardID: studyCards[activeCardIndex].id,
            answer: answer,
            direction: direction
        )
    }

    private func submitAnswer(
        cardID: Int,
        answer: FlashcardSession.Answer,
        direction: CGSize
    ) {
        guard let cardIndex = studyCards.firstIndex(
            where: {
                $0.id == cardID && $0.phase == .active
            }
        ) else {
            return
        }

        let entry = studyCards[cardIndex].entry
        let destination = dismissalDestination(for: direction)

        // This card keeps its own state while leaving.
        studyCards[cardIndex].phase = .dismissing

        withAnimation(.easeIn(duration: dismissalDuration)) {
            studyCards[cardIndex].offset = destination
        }

        recordAnswer(answer, for: entry)

        if let nextIndex = studyCards.indices
            .filter({ studyCards[$0].phase == .queued })
            .min(by: {
                studyCards[$0].order < studyCards[$1].order
            }) {

            // Prevent the underlying card from snapping into position.
            withAnimation(.smooth(duration: 0.2)) {
                studyCards[nextIndex].phase = .active
            }
        }

        Task { @MainActor in
            // Slight buffer prevents removal before the animation's final frame.
            try? await Task.sleep(
                for: .seconds(dismissalDuration + 0.05)
            )

            studyCards.removeAll { $0.id == cardID && $0.phase == .dismissing }
        }
    }

    private func dismissalDestination(
        for direction: CGSize
    ) -> CGSize {
        let magnitude = max(
            (
                direction.width * direction.width +
                direction.height * direction.height
            ).squareRoot(),
            1
        )

        return CGSize(
            width: direction.width / magnitude * dismissalDistance,
            height: direction.height / magnitude * dismissalDistance
        )
    }

    private func reshuffle() {
        flashcardSession.reshuffleRemaining()
        rebuildCards(from: flashcardSession.currentIndex)
    }

    private func restartSession() {
        recordedReviews.forEach(modelContext.delete)
        recordedReviews.removeAll()

        let cards = flashcardSession.cards
        flashcardSession = FlashcardSession(listName: flashcardSession.listName, cards: cards)
        rebuildCards(from: 0)

        studySession?.correctCount = 0
        studySession?.wrongCount = 0
        studySession?.completedAt = nil
    }

    private func rebuildCards(from startIndex: Int) {
        studyCards = flashcardSession.cards.dropFirst(startIndex).enumerated().map { offset, entry in
            StudyCard(entry: entry, order: startIndex + offset, phase: offset == 0 ? .active : .queued)
        }
    }

    private func startSessionIfNeeded() {
        guard
            studySession == nil,
            !flashcardSession.cards.isEmpty
        else {
            return
        }

        let record = StudySession(
            mode: .flashcards,
            listName: flashcardSession.listName,
            totalCardCount: flashcardSession.cards.count
        )

        modelContext.insert(record)
        studySession = record
    }

    private func recordAnswer(
        _ answer: FlashcardSession.Answer,
        for entry: DictionaryEntrySummary
    ) {
        let review = StudyReviewRecord(
            entryID: entry.id,
            wasCorrect: answer == .correct,
            mode: .flashcards,
            direction: showsMeaningFirst ? .meaningToKorean : .koreanToMeaning
        )

        modelContext.insert(review)
        recordedReviews.append(review)

        flashcardSession.answer(answer)
        synchronizeRecord()
    }

    private func undoAnswer() {
        guard
            canUndo,
            let review = recordedReviews.popLast()
        else {
            return
        }

        let startingOffset = CGSize(
            width: review.wasCorrect
                ? dismissalDistance
                : -dismissalDistance,
            height: 0
        )

        modelContext.delete(review)
        flashcardSession.undo()

        // Move the currently active card back underneath.
        if let activeCardIndex {
            studyCards[activeCardIndex].phase = .queued
            studyCards[activeCardIndex].offset = .zero
            studyCards[activeCardIndex].isFlipped = false
        }

        guard let restoredEntry = flashcardSession.currentCard else {
            synchronizeRecord()
            return
        }

        var restoredCard = StudyCard(
            entry: restoredEntry,
            order: flashcardSession.currentIndex,
            phase: .active
        )

        // Begin where the card previously disappeared.
        restoredCard.offset = startingOffset

        let restoredCardID = restoredCard.id

        studyCards.append(restoredCard)
        studyCards.sort { $0.order < $1.order }

        synchronizeRecord()

        Task { @MainActor in
            // Allow SwiftUI to render the card at its starting position first.
            await Task.yield()

            guard let restoredIndex = studyCards.firstIndex(
                where: { $0.id == restoredCardID }
            ) else {
                return
            }

            withAnimation(
                .spring(
                    response: 0.45,
                    dampingFraction: 0.82
                )
            ) {
                studyCards[restoredIndex].offset = .zero
            }
        }
    }

    private func synchronizeRecord() {
        guard let studySession else { return }

        studySession.correctCount = flashcardSession.correctCount
        studySession.wrongCount = flashcardSession.wrongCount
        studySession.completedAt =
            flashcardSession.isComplete ? .now : nil
    }
}

private struct FlashcardDeckView: View {
    @Binding var cards: [StudyCard]

    let swipeThreshold: CGFloat
    let showsMeaningFirst: Bool
    let onAnswer: (
        Int,
        FlashcardSession.Answer,
        CGSize
    ) -> Void

    private var activeOrder: Int? {
        cards.first(where: { $0.phase == .active })?.order
    }

    private var activeDragProgress: CGFloat {
        guard let activeCard = cards.first(
            where: { $0.phase == .active }
        ) else {
            return 0
        }

        return min(
            abs(activeCard.offset.width) / swipeThreshold,
            1
        )
    }

    var body: some View {
        ZStack {
            // Important: use cards, not $cards.
            ForEach(cards) { card in
                let isActive = card.phase == .active
                let isDismissing = card.phase == .dismissing
                let isNext =
                    card.phase == .queued &&
                    card.order == (activeOrder ?? -2) + 1

                let isVisible =
                    isActive ||
                    isDismissing ||
                    isNext

                let stackScale: CGFloat =
                    isNext
                    ? 0.94 + (0.06 * activeDragProgress)
                    : 1

                let stackOffset: CGFloat =
                    isNext
                    ? 14 * (1 - activeDragProgress)
                    : 0

                let textOpacity: Double =
                    isNext
                    ? Double(activeDragProgress)
                    : 1

                FlashcardCardView(
                    card: card,
                    isActive: isActive,
                    swipeThreshold: swipeThreshold,
                    stackScale: stackScale,
                    stackOffset: stackOffset,
                    textOpacity: textOpacity,
                    showsMeaningFirst: showsMeaningFirst,
                    onOffsetChange: { offset in
                        setOffset(offset, for: card.id)
                    },
                    onFlip: {
                        flipCard(card.id)
                    },
                    onAnswer: { answer, direction in
                        onAnswer(card.id, answer, direction)
                    }
                )
                .opacity(isVisible ? 1 : 0)
                .allowsHitTesting(isActive)
                .accessibilityHidden(!isActive)
                .zIndex(Double(cards.count - card.order))
            }
        }
    }

    private func setOffset(
        _ offset: CGSize,
        for cardID: Int
    ) {
        guard let index = cards.firstIndex(
            where: { $0.id == cardID }
        ) else {
            return
        }

        cards[index].offset = offset
    }

    private func flipCard(_ cardID: Int) {
        guard let index = cards.firstIndex(
            where: { $0.id == cardID }
        ) else {
            return
        }

        cards[index].isFlipped.toggle()
    }
}

private struct FlashcardProgressView: View {
    let currentCardNumber: Int
    let totalCardCount: Int
    let progress: Double
    let wrongProgress: Double

    var body: some View {
        VStack {
            Text("\(currentCardNumber) of \(totalCardCount)")
                .foregroundStyle(.secondary)

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .foregroundStyle(.background.secondary)

                    Capsule()
                        .frame(
                            width: geometry.size.width * progress
                        )
                        .foregroundStyle(.accent)

                    Capsule()
                        .frame(
                            width: geometry.size.width * wrongProgress
                        )
                        .foregroundStyle(.red)
                }
            }
            .frame(height: 4)
        }
    }
}

private struct FlashcardControlsView: View {
    let canUndo: Bool
    let canAnswer: Bool
    let dragWidth: CGFloat
    let swipeThreshold: CGFloat
    
    let onUndo: () -> Void
    let onWrong: () -> Void
    let onCorrect: () -> Void
    let onRestart: () -> Void
    
    private var isPastThreshold: Bool {
        abs(dragWidth) >= swipeThreshold
    }
    
    var body: some View {
        HStack {
            Button {
                if canUndo { onUndo() }
            } label: {
                Image(systemName: "arrow.uturn.backward")
                    .font(.title)
            }
            .frame(width: 66, height: 66)
            .glassEffect(.regular.interactive(), in: Circle())
            .allowsHitTesting(canUndo)
            .contextMenu {
                Button("Restart Session", systemImage: "arrow.counterclockwise", action: onRestart)
            }
            
            Spacer()
            
            Button(role: .destructive, action: onWrong) {
                Image(systemName: "xmark")
                    .font(.title)
            }
            .frame(width: 66, height: 66)
            .glassEffect(.regular.interactive(), in: Circle())
            .offset(
                y: isPastThreshold && dragWidth < 0 ? -20 : 0
            )
            .allowsHitTesting(canAnswer)
            
            Spacer()
            
            Button(action: onCorrect) {
                Image(systemName: "checkmark")
                    .font(.title)
            }
            .foregroundStyle(.white)
            .frame(width: 66, height: 66)
            .glassEffect(
                .regular.interactive().tint(.accent),
                in: Circle()
            )
            .offset(
                y: isPastThreshold && dragWidth > 0 ? -20 : 0
            )
            .allowsHitTesting(canAnswer)
        }
        .animation(.bouncy, value: isPastThreshold)
        .padding(.horizontal, 24)
    }
}

#Preview {
    NavigationStack {
        FlashcardStudyView(
            session: FlashcardSession(
                listName: "Example",
                cards: [
                    DictionaryEntrySummary(
                        id: 1,
                        title: "한국어",
                        subtext: "Korean"
                    ),
                    DictionaryEntrySummary(
                        id: 2,
                        title: "일본어",
                        subtext: "Japanese"
                    ),
                    DictionaryEntrySummary(
                        id: 3,
                        title: "중국어",
                        subtext: "Chinese"
                    )
                ]
            )
        )
    }
    .modelContainer(for: StudySession.self, inMemory: true)
}
