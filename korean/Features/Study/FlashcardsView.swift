//
//  FlashcardsView.swift
//  korean
//
//  Created by Phoenix Fisher on 12/5/26.
//

import SwiftUI
import SwiftData

struct FlashcardsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var recordedReviews: [StudyReviewRecord] = []
    @State private var studySession: StudySession?
    @State private var flashcardSession: FlashcardSession
    
    @State private var dragOffset: CGSize = .zero
    @State private var isDismissing = false
    
    private var dragTintColor: Color { dragOffset.width >= 0 ? .accentColor : .red }
    private var dragTintOpacity: Double { min(Double(abs(dragOffset.width) / swipeThreshold), 1) * 0.6 }
    private var isPastSwipeThreshold: Bool { abs(dragOffset.width) >= swipeThreshold }

    private let swipeThreshold: CGFloat = 120
    
    private var dragProgress: CGFloat {
        min(abs(dragOffset.width) / swipeThreshold, 1)
    }
    
    init(session: FlashcardSession) {
        _flashcardSession = State(initialValue: session)
    }
    
    var body: some View {
        VStack {
            if flashcardSession.cards.isEmpty {
                ContentUnavailableView(
                    "No Cards",
                    systemImage: "rectangle.on.rectangle",
                    description: Text("Add some entries to this list before studying.")
                )
            } else if flashcardSession.isComplete {
                VStack(spacing: 8) {
                    Text("Session Complete")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("\(flashcardSession.correctCount) correct")
                    Text("\(flashcardSession.wrongCount) to review")
                }
            } else {
                if let card = flashcardSession.currentCard {
                    VStack(spacing: 24) {
                        VStack {
                            Text("\(flashcardSession.currentIndex) of \(flashcardSession.cards.count)")
                                .foregroundStyle(.secondary)
                            
                            GeometryReader { geo in
                                ZStack {
                                    Capsule()
                                    Capsule()
                                        .frame(width: geo.size.width * flashcardSession.progress)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .foregroundStyle(.accent)
                                    Capsule()
                                        .frame(width: geo.size.width * (Double(flashcardSession.wrongCount) / Double(flashcardSession.cards.count)))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .foregroundStyle(.red)
                                }
                                .foregroundStyle(.background.secondary)
                            }
                            .frame(height: 4)
                        }
                        
                        ZStack {
                            if let nextCard = flashcardSession.nextCard {
                                FlashcardCardView(
                                    card: nextCard,
                                    isFlipped: false,
                                    textOpacity: Double(dragProgress),
                                    onFlip: {}
                                )
                                .scaleEffect(0.94 + (0.06 * dragProgress))
                                .offset(y: 14 * (1 - dragProgress))
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                            }
                            
                            FlashcardCardView(
                                card: card,
                                isFlipped: flashcardSession.isAnswerShowing,
                                backgroundColor: dragTintColor,
                                backgroundOpacity: dragTintOpacity
                            ) {
                                flashcardSession.toggleAnswer()
                            }
                            .offset(dragOffset)
                            .rotationEffect(.degrees(Double(dragOffset.width / 25)))
                            .zIndex(1)
                            .highPriorityGesture(
                                DragGesture(minimumDistance: 15)
                                    .onChanged { value in
                                        guard !isDismissing else { return }
                                        dragOffset = value.translation
                                    }
                                    .onEnded { value in
                                        let projectedOffset = value.predictedEndTranslation
                                        
                                        guard abs(projectedOffset.width) >= swipeThreshold else {
                                            withAnimation(.spring(duration: 0.3)) {
                                                dragOffset = .zero
                                            }
                                            return
                                        }
                                        
                                        submitAnswer(
                                            projectedOffset.width > 0 ? .correct : .wrong,
                                            direction: projectedOffset
                                        )
                                    }
                            )
                        }
                        
                        HStack {
                            Button {
                                undoAnswer()
                            } label: {
                                Image(systemName: "arrow.uturn.backward")
                                    .font(.title)
                            }
                            .frame(width: 66, height: 66)
                            .glassEffect(.regular.interactive(), in: Circle())
                            .disabled(!flashcardSession.canUndo)
                            
                            Spacer()
                            
                            Button(role: .destructive) {
                                recordAnswer(.wrong)
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.title)
                            }
                            .frame(width: 66, height: 66)
                            .glassEffect(.regular.interactive(), in: Circle())
                            .offset(y: isPastSwipeThreshold && dragOffset.width < 0 ? -20 : 0)
                            
                            Spacer()
                            
                            Button {
                                recordAnswer(.correct)
                            } label: {
                                Image(systemName: "checkmark")
                                    .font(.title)
                            }
                            .foregroundStyle(.white)
                            .frame(width: 66, height: 66)
                            .glassEffect(.regular.interactive().tint(.accent), in: Circle())
                            .offset(y: isPastSwipeThreshold && dragOffset.width >= 0 ? -20 : 0)
                        }
                        .animation(.bouncy, value: isPastSwipeThreshold)
                        .padding(.horizontal, 24)
                    }
                    .padding([.horizontal, .bottom])
                }
            }
        }
        .navigationTitle(flashcardSession.listName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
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
    
    private func submitAnswer(_ answer: FlashcardSession.Answer, direction: CGSize) {
        guard !isDismissing else { return }
        isDismissing = true

        let magnitude = max(sqrt(direction.width * direction.width + direction.height * direction.height), 1)
        let destination = CGSize(width: direction.width / magnitude * 700, height: direction.height / magnitude * 700)

        withAnimation(.easeOut(duration: 0.2)) {
            dragOffset = destination
        }

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(200))

            recordAnswer(answer)
            dragOffset = .zero
            isDismissing = false
        }
    }
    
    private func startSessionIfNeeded() {
        guard studySession == nil, !flashcardSession.cards.isEmpty else { return }

        let record = StudySession(
            mode: .flashcards,
            listName: flashcardSession.listName,
            totalCardCount: flashcardSession.cards.count
        )

        modelContext.insert(record)
        studySession = record
    }
    
    private func recordAnswer(_ answer: FlashcardSession.Answer) {
        guard let card = flashcardSession.currentCard else { return }

        let review = StudyReviewRecord(
            entryID: card.id,
            wasCorrect: answer == .correct,
            mode: .flashcards,
            direction: .koreanToMeaning
        )

        modelContext.insert(review)
        recordedReviews.append(review)

        flashcardSession.answer(answer)
        synchronizeRecord()
    }

    private func undoAnswer() {
        guard let review = recordedReviews.popLast() else { return }

        modelContext.delete(review)
        flashcardSession.undo()
        synchronizeRecord()
    }

    private func synchronizeRecord() {
        guard let studySession else { return }

        studySession.correctCount = flashcardSession.correctCount
        studySession.wrongCount = flashcardSession.wrongCount
        studySession.completedAt = flashcardSession.isComplete ? .now : nil
    }
}

struct FlashcardCardView: View {
    let card: DictionaryEntrySummary
    let isFlipped: Bool
    var textOpacity: Double = 1
    var backgroundColor: Color? = nil
    var backgroundOpacity: Double? = nil
    let onFlip: () -> Void
    
    // Flip ui help
    @State private var rotation = 0.0
    @State private var isAnimating = false
    private let halfDuration = 0.175

    var body: some View {
        Button(action: flip) {
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(.background.secondary)
                    .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
                
                if let backgroundColor, let backgroundOpacity {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(backgroundColor)
                        .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
                        .opacity(backgroundOpacity)
                }
                
                Group {
                    if !isFlipped {
                        // Front
                        Text(card.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .padding()
                    } else {
                        // Back
                        Text(card.subtext ?? "No definition available")
                            .font(.title2)
                            .multilineTextAlignment(.center)
                            .padding()
                    }
                }
                .opacity(textOpacity)
            }
            .frame(maxWidth: .infinity, minHeight: 320)
            .rotation3DEffect(.degrees(rotation), axis: (x: 0, y: 1, z: 0), perspective: 0.5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            isFlipped
                ? card.subtext ?? "No definition available"
                : card.title
        )
        .accessibilityHint("Double tap to flip the card")
    }
    
    private func flip() {
        guard !isAnimating else { return }
        isAnimating = true

        withAnimation(.easeIn(duration: halfDuration)) {
            rotation = 90
        }

        Task { @MainActor in
            try? await Task.sleep(for: .seconds(halfDuration))

            withTransaction(Transaction(animation: nil)) {
                onFlip()
                rotation = -90
            }

            withAnimation(.easeOut(duration: halfDuration)) {
                rotation = 0
            }

            try? await Task.sleep(for: .seconds(halfDuration))
            isAnimating = false
        }
    }

}

#Preview {
    FlashcardsView(session: FlashcardSession(listName: "Example", cards: [
        DictionaryEntrySummary(id: 1, title: "한국어", subtext: "Korean"),
        DictionaryEntrySummary(id: 2, title: "일본어", subtext: "Japanese"),
        DictionaryEntrySummary(id: 3, title: "중국어", subtext: "Chinese"),
        DictionaryEntrySummary(id: 4, title: "태국어", subtext: "Thai"),
        DictionaryEntrySummary(id: 5, title: "한국", subtext: "Korea"),
        DictionaryEntrySummary(id: 6, title: "왜", subtext: "Why")
    ]))
    .modelContainer(for: StudySession.self, inMemory: true)
}
