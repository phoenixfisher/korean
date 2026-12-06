//
//  FlashcardsView.swift
//  korean
//
//  Created by Phoenix Fisher on 12/5/26.
//

import SwiftUI
import SwiftData

struct FlashcardsView: View {
    @State private var session: FlashcardSession
    
    @State private var dragOffset: CGSize = .zero
    @State private var isDismissing = false
    
    private var dragTintColor: Color { dragOffset.width >= 0 ? .accentColor : .red }
    private var dragTintOpacity: Double { min(Double(abs(dragOffset.width) / swipeThreshold), 1) * 0.3 }
    private var isPastSwipeThreshold: Bool { abs(dragOffset.width) >= swipeThreshold }

    private let swipeThreshold: CGFloat = 120
    
    private var dragProgress: CGFloat {
        min(abs(dragOffset.width) / swipeThreshold, 1)
    }
    
    init(session: FlashcardSession) {
        _session = State(initialValue: session)
    }
    
    var body: some View {
        VStack {
            if session.cards.isEmpty {
                ContentUnavailableView(
                    "No Cards",
                    systemImage: "rectangle.on.rectangle",
                    description: Text("Add some entries to this list before studying.")
                )
            } else if session.isComplete {
                VStack(spacing: 8) {
                    Text("Session Complete")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("\(session.correctCount) correct")
                    Text("\(session.wrongCount) to review")
                }
            } else {
                if let card = session.currentCard {
                    VStack(spacing: 24) {
                        VStack {
                            Text("\(session.currentIndex) of \(session.cards.count)")
                                .foregroundStyle(.secondary)
                            
                            GeometryReader { geo in
                                ZStack {
                                    Capsule()
                                    Capsule()
                                        .frame(width: geo.size.width * session.progress)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .foregroundStyle(.accent)
                                    Capsule()
                                        .frame(width: geo.size.width * (Double(session.wrongCount) / Double(session.cards.count)))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .foregroundStyle(.red)
                                }
                                .foregroundStyle(.background.secondary)
                            }
                            .frame(height: 4)
                        }

                        ZStack {
                            if let nextCard = session.nextCard {
                                FlashcardCardView(
                                    card: nextCard,
                                    isFlipped: false,
                                    onFlip: {}
                                )
                                .scaleEffect(0.94 + (0.06 * dragProgress))
                                .offset(y: 14 * (1 - dragProgress))
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                            }

                            FlashcardCardView(
                                card: card,
                                isFlipped: session.isAnswerShowing
                            ) {
                                withAnimation(.easeInOut(duration: 0.35)) {
                                    session.toggleAnswer()
                                }
                            }
                            .overlay {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 24)
                                        .fill(dragTintColor.opacity(dragTintOpacity))

                                    if isPastSwipeThreshold {
                                        ZStack {
                                            Color.clear
                                                .frame(width: 80, height: 80)
                                                .glassEffect(.regular.tint(dragTintColor), in: Circle())

                                            Image(systemName: dragOffset.width >= 0 ? "checkmark" : "xmark")
                                                .font(.title.bold())
                                                .foregroundStyle(.white)
                                        }
                                        .frame(width: 80, height: 80)
                                        .transition(.scale(scale: 0.65).combined(with: .opacity))
                                    }
                                }
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                                .animation(.bouncy, value: isPastSwipeThreshold)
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
                                session.undo()
                            } label: {
                                Image(systemName: "arrow.uturn.backward")
                                    .font(.title)
                            }
                            .frame(width: 66, height: 66)
                            .glassEffect(.regular.interactive(), in: Circle())
                            .disabled(!session.canUndo)
                            
                            Spacer()
                            
                            Button(role: .destructive) {
                                session.answer(.wrong)
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.title)
                            }
                            .frame(width: 66, height: 66)
                            .glassEffect(.regular.interactive(), in: Circle())
                            
                            Spacer()
                            
                            Button {
                                session.answer(.correct)
                            } label: {
                                Image(systemName: "checkmark")
                                    .font(.title)
                            }
                            .foregroundStyle(.white)
                            .frame(width: 66, height: 66)
                            .glassEffect(.regular.interactive().tint(.accent), in: Circle())
                        }
                        .padding(.horizontal, 24)
                    }
                    .padding([.horizontal, .bottom])
                }
            }
        }
        .navigationTitle(session.listName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
        .sensoryFeedback(
            .impact(weight: .medium),
            trigger: isPastSwipeThreshold
        ) { oldValue, newValue in
            !oldValue && newValue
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

            session.answer(answer)
            dragOffset = .zero
            isDismissing = false
        }
    }
}

struct FlashcardCardView: View {
    let card: DictionaryEntrySummary
    let isFlipped: Bool
    let onFlip: () -> Void

    var body: some View {
        Button(action: onFlip) {
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(.background.secondary)
                    .shadow(color: .black.opacity(0.1), radius: 10, y: 5)

                // Front
                VStack(spacing: 16) {
                    Text("Korean")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(card.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("Tap to reveal")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .opacity(isFlipped ? 0 : 1)

                // Back
                VStack(spacing: 16) {
                    Text("Meaning")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(card.subtext ?? "No definition available")
                        .font(.title2)
                        .multilineTextAlignment(.center)

                    Text("Tap to flip back")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                .opacity(isFlipped ? 1 : 0)
            }
            .frame(maxWidth: .infinity, minHeight: 320)
            .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0), perspective: 0.5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            isFlipped
                ? card.subtext ?? "No definition available"
                : card.title
        )
        .accessibilityHint("Double tap to flip the card")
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
}
