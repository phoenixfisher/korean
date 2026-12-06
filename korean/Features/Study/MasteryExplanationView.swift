//
//  MasteryExplanationView.swift
//  korean
//
//  Created by Phoenix Fisher on 12/7/26.
//

import SwiftUI

struct MasteryExplanationView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                MasteryIntroduction()
                Divider()
                MasteryLevelsExplanation()
                Divider()
                MasteryRetentionNote()
            }
            .padding()
        }
        .navigationTitle("Mastery")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct MasteryIntroduction: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Mastery measures durable recall")
                .font(.title2.bold())

            Text(
                "A word advances when you remember it correctly after time has passed—not simply by answering it repeatedly in one session."
            )
            .foregroundStyle(.secondary)
        }
    }
}

private struct MasteryLevelsExplanation: View {
    var body: some View {
        VStack(spacing: 20) {
            MasteryLevelRow(
                level: .new,
                explanation: "You haven't reviewed this word yet."
            )

            MasteryLevelRow(
                level: .learning,
                explanation: "You have reviewed it, but haven't recalled it after a full day."
            )

            MasteryLevelRow(
                level: .familiar,
                explanation: "You recalled it correctly after at least 1 day."
            )

            MasteryLevelRow(
                level: .strong,
                explanation: "You recalled it correctly after at least 7 days."
            )

            MasteryLevelRow(
                level: .mastered,
                explanation: "You recalled it correctly after at least 30 days."
            )
        }
    }
}

private struct MasteryLevelRow: View {
    let level: MasteryLevel
    let explanation: LocalizedStringResource

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(level.color)
                .frame(width: 18, height: 18)
                .padding(.top, 5)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(level.rawValue)
                    .font(.headline)

                Text(explanation)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct MasteryRetentionNote: View {
    var body: some View {
        Label {
            Text(
                "An incorrect answer resets the retained interval, giving the word another chance to build lasting recall."
            )
        } icon: {
            Image(systemName: "arrow.counterclockwise")
                .foregroundStyle(.secondary)
        }
        .font(.subheadline)
    }
}

#Preview {
    NavigationStack {
        MasteryExplanationView()
    }
}
