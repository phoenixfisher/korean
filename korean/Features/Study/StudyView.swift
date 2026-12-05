//
//  StudyView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/14/26.
//

import SwiftUI

enum StudyMode: Identifiable, CaseIterable {
    var id: Self { self }
    
    case flashcards
    case multipleChoice
    case typing
    case hanja
    
    var displayName: String {
        switch self {
        case .flashcards: "Flashcards"
        case .multipleChoice: "Multiple Choice"
        case .typing: "Typing"
        case .hanja: "Hanja"
        }
    }
    
    var symbol: String {
        switch self {
        case .flashcards: "rectangle.on.rectangle"
        case .multipleChoice: "list.bullet.circle"
        case .typing: "keyboard"
        case .hanja: "character.book.closed"
        }
    }
}

struct StudyView: View {
    @State private var currentMode: StudyMode?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                NavigationLink {
                    StudyModeView(mode: currentMode)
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
