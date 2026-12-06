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

                        FlashcardCardView(card: card, isFlipped: session.isAnswerShowing) {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                session.toggleAnswer()
                            }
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
                    .padding()
                }
            }
        }
        .navigationTitle(session.listName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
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
                    .shadow(
                        color: .black.opacity(0.1),
                        radius: 10,
                        y: 5
                    )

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
                .rotation3DEffect(
                    .degrees(180),
                    axis: (x: 0, y: 1, z: 0)
                )
                .opacity(isFlipped ? 1 : 0)
            }
            .frame(maxWidth: .infinity, minHeight: 320)
            .rotation3DEffect(
                .degrees(isFlipped ? 180 : 0),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.5
            )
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
        DictionaryEntrySummary(id: 1, title: "일본어", subtext: "Japanese"),
        DictionaryEntrySummary(id: 1, title: "중국어", subtext: "Chinese"),
        DictionaryEntrySummary(id: 1, title: "태국어", subtext: "Thai"),
        DictionaryEntrySummary(id: 1, title: "한국", subtext: "Korea"),
        DictionaryEntrySummary(id: 1, title: "왜", subtext: "Why")
    ]))
}
