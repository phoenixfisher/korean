//
//  DictionaryEntryView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/14/26.
//

import SwiftUI

struct DictionaryEntryView: View {
    let summary: DictionaryEntrySummary
    
    @State private var entry: DictionaryEntry?
    @State private var errorMessage: String?
    
    private let dictionary = DictionaryStore()
    
    var body: some View {
        Group {
            if let entry {
                List {
                    Section {
                        GeneralInfoRow(type: "Romanization", info: "NA")
                        GeneralInfoRow(type: "Pronuncation", info: "NA")
                    }
                    
                    Section("TRANSLATION") {
                        Text(summary.englishLemma ?? "Translation unavailable")
                    }
                    
                    if !entry.hanja.isEmpty {
                        Section("HANJA IN THIS WORD") {
                            ForEach(entry.hanja) { hanja in
                                HanjaRow(hanja: hanja)
                            }
                        }
                    }
                    
                    if !entry.senses.isEmpty {
                        Section("EXAMPLES") {
                            ForEach(entry.senses) { sense in
                                ForEach(sense.examples, id: \.self) { example in
                                    ExampleRow(example: example)
                                }
                            }
                        }
                    }
                    
                    Section("NOTE") {
                        Button("Add a note") { }
                        Button("Send feedback") { }
                    }
                }
                .listStyle(.grouped)
                .navigationTitle(entry.lemma)
            } else if let errorMessage {
                ContentUnavailableView(
                    "Entry unavailable",
                    systemImage: "exclamationmark.triangle",
                    description: Text(errorMessage)
                )
            } else {
                ProgressView()
            }
        }
        .navigationTitle(summary.lemma)
        .task(id: summary.id) {
            await loadEntry()
        }
    }
    
    private func loadEntry() async {
        do {
            let loadedEntry = try await dictionary.entry(id: summary.id)
            try Task.checkCancellation()
            entry = loadedEntry
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func GeneralInfoRow(type: String, info: String) -> some View {
        HStack(spacing: 18) {
            Text(type)
                .foregroundStyle(Color.secondary)
                .frame(width: 100, alignment: .trailing)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            
            Text(info)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    private func HanjaRow(hanja: HanjaEntry) -> some View {
        NavigationLink {
            HanjaView(hanja: hanja)
        } label: {
            HStack(spacing: 18) {
                Text(hanja.character)
                    .foregroundStyle(Color.secondary)
                
                Text(hanja.englishDefinition ?? "English definition unavailable")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
    
    private func ExampleRow(example: Example) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(example.korean)
            
            if let english = example.english, !english.isEmpty {
                Text(english)
                    .font(.callout)
                    .foregroundStyle(Color.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    NavigationStack {
        DictionaryEntryView(
            summary: DictionaryEntrySummary(
                id: 53050,
                lemma: "한국어",
                englishLemma: "Korean language"
            )
        )
    }
}
