//
//  FlashcardCardView.swift
//  korean
//
//  Created by Phoenix Fisher on 12/11/26.
//

import SwiftUI

enum CardPhase: Equatable {
    case queued
    case active
    case dismissing
}

struct StudyCard: Identifiable {
    let entry: DictionaryEntrySummary
    let order: Int

    var offset: CGSize = .zero
    var isFlipped = false
    var phase: CardPhase
    
    // Using order means duplicate dictionary entries would still be unique cards.
    var id: Int { order }
}

struct FlashcardCardView: View {
    let card: StudyCard
    let isActive: Bool
    let swipeThreshold: CGFloat
    let stackScale: CGFloat
    let stackOffset: CGFloat
    let textOpacity: Double
    let showsMeaningFirst: Bool

    let onOffsetChange: (CGSize) -> Void
    let onFlip: () -> Void
    let onAnswer: (FlashcardSession.Answer, CGSize) -> Void

    @State private var flipRotation = 0.0
    @State private var isFlipping = false

    private let halfFlipDuration = 0.175

    private var dragColor: Color {
        card.offset.width >= 0 ? .accentColor : .red
    }

    private var dragColorOpacity: Double {
        min(Double(abs(card.offset.width) / swipeThreshold), 1) * 0.6
    }

    var body: some View {
        Button(action: flip) {
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(.background.secondary)
                    .shadow(
                        color: .black.opacity(0.1),
                        radius: 10,
                        y: 5
                    )

                RoundedRectangle(cornerRadius: 24)
                    .fill(dragColor)
                    .opacity(dragColorOpacity)

                Group {
                    if card.isFlipped {
                        Text(showsMeaningFirst ? card.entry.title : card.entry.subtext ?? "No definition available")
                            .font(.title2)
                            .multilineTextAlignment(.center)
                            .padding()
                    } else {
                        Text(showsMeaningFirst ? card.entry.subtext ?? "No definition available" : card.entry.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                            .padding()
                    }
                }
                .opacity(textOpacity)
            }
            .frame(maxWidth: .infinity, minHeight: 320)
            .rotation3DEffect(
                .degrees(flipRotation),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.5
            )
        }
        .buttonStyle(.plain)
        .scaleEffect(stackScale)
        .offset(
            x: card.offset.width,
            y: card.offset.height + stackOffset
        )
        .rotationEffect(
            .degrees(Double(card.offset.width / 25))
        )
        .highPriorityGesture(dragGesture)
        .accessibilityLabel(
            card.isFlipped != showsMeaningFirst
                ? card.entry.subtext ?? "No definition available"
                : card.entry.title
        )
        .accessibilityHint("Double tap to flip the card")
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 15)
            .onChanged { value in
                guard isActive, !isFlipping else { return }
                onOffsetChange(value.translation)
            }
            .onEnded { value in
                guard isActive, !isFlipping else { return }

                let projectedOffset = value.predictedEndTranslation

                guard abs(projectedOffset.width) >= swipeThreshold else {
                    withAnimation(.spring(duration: 0.3)) {
                        onOffsetChange(.zero)
                    }
                    return
                }

                let answer: FlashcardSession.Answer =
                    projectedOffset.width > 0 ? .correct : .wrong

                onAnswer(answer, projectedOffset)
            }
    }

    private func flip() {
        guard isActive, !isFlipping else { return }

        isFlipping = true

        withAnimation(.easeIn(duration: halfFlipDuration)) {
            flipRotation = 90
        }

        Task { @MainActor in
            try? await Task.sleep(for: .seconds(halfFlipDuration))

            withTransaction(Transaction(animation: nil)) {
                onFlip()
                flipRotation = -90
            }

            withAnimation(.easeOut(duration: halfFlipDuration)) {
                flipRotation = 0
            }

            try? await Task.sleep(for: .seconds(halfFlipDuration))
            isFlipping = false
        }
    }
}
