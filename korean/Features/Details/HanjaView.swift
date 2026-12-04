//
//  HanjaView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/16/26.
//

import SwiftUI

struct HanjaView: View {
    let hanja: HanjaEntry
    
    private let dictionary = DictionaryStore()
    
    @State private var words: [DictionaryEntrySummary] = []
    @State private var wordsError: String?
    @State private var isLoadingWords = false
    @State private var wordListLength = 5
    
    var body: some View {
        List {
            Section {
                if let englishDefinition = hanja.englishDefinition, !englishDefinition.isEmpty {
                    Text(englishDefinition)
                }
            } header: {
                Text(hanja.character)
                    .font(.largeTitle)
                    .bold()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(.primary)
            }
            
            Section(hanja.readings.count > 1 ? "READINGS" : "READING") {
                ForEach(hanja.readings) { reading in
                    LabeledContent(reading.koreanHuneum, value: hanja.character)
                }
            }
            
            Section {
                if isLoadingWords {
                    ProgressView()
                } else if let wordsError {
                    Text(wordsError)
                        .foregroundStyle(.secondary)
                } else if words.isEmpty {
                    Text("No words found that contain this Hanja.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(words.prefix(wordListLength)) { word in
                        NavigationLink {
                            DictionaryEntryView(summary: word)
                        } label: {
                            EntryNavLabelView(entry: word)
                        }
                    }
                    
                    if words.count > wordListLength {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                wordListLength += 5
                            }
                        } label: {
                            HStack {
                                Text("More...")
                                
                                Spacer()
                                
                                Text("\(wordListLength) of \(words.count)")
                                    .foregroundStyle(.secondary)
                                    .font(.callout)
                            }
                        }
                    }
                }
            } header: {
                Text("WORDS CONTAINING THIS HANJA\(words.isEmpty ? "" : ":") \(words.count)")
            }
            
            Section("MORE") {
                Button("Add a note") { }
                Button("Send feedback") { }
            }
        }
        .listStyle(.grouped)
        .navigationTitle(hanja.character)
        .task(id: hanja.character) {
            await loadWords()
        }
    }
    
    private func loadWords() async {
        isLoadingWords = true
        wordsError = nil
        
        do {
            let loadedWords = try await dictionary.words(containingHanja: hanja.character)
            
            try Task.checkCancellation()
            words = loadedWords
            isLoadingWords = false
        } catch is CancellationError {
            return
        } catch {
            words = []
            wordsError = error.localizedDescription
            isLoadingWords = false
        }
    }
}
