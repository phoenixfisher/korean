//
//  FlashcardsView.swift
//  korean
//
//  Created by Phoenix Fisher on 12/5/26.
//

import SwiftUI

struct FlashcardsView: View {
    @Environment(\.dismiss) private var dismiss
    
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
                ContentUnavailableView {
                    Label("Session Complete", systemImage: "checkmark.circle")
                } description: {
                    Text(
                        "\(session.correctCount) correct and \(session.wrongCount) to review."
                    )
                } actions: {
                    Button("Done") {
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else if let card = session.currentCard {
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        ProgressView(value: session.progress)
                        
                        Text("\(session.currentIndex + 1) of \(session.cards.count)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Button {
                        session.revealAnswer()
                    } label: {
                        VStack(spacing: 20) {
                            Text(card.title)
                                .font(.largeTitle)
                                .fontWeight(.semibold)
                            
                            if session.isAnswerShowing {
                                Divider()
                                
                                Text(card.subtext ?? "No definition available")
                                    .font(.title3)
                                    .foregroundStyle(.secondary)
                            } else {
                                Text("Tap to reveal")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 280)
                        .padding()
                        .background(
                            .background.secondary,
                            in: RoundedRectangle(cornerRadius: 24)
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(session.isAnswerShowing)
                    
                    if session.isAnswerShowing {
                        HStack(spacing: 12) {
                            Button {
                                session.answer(.wrong)
                            } label: {
                                Label("Again", systemImage: "arrow.counterclockwise")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            
                            Button {
                                session.answer(.correct)
                            } label: {
                                Label("Got It", systemImage: "checkmark")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                }
            }
        }
        .navigationTitle(session.listName)
        .navigationBarTitleDisplayMode(.inline)
    }
}
