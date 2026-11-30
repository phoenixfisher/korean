//
//  DictionaryEntryView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/14/26.
//

import SwiftUI

struct DictionaryEntryView: View {
    let word: DictionaryEntry
    
    var body: some View {
        List {
            Section {
                GeneralInfoRow(type: "Romanization", info: "NA")
                GeneralInfoRow(type: "Pronuncation", info: "NA")
            }
            
            Section("TRANSLATION") {
                Text(word.lemma)
            }
            
            if !word.hanja.isEmpty {
                Section("HANJA IN THIS WORD") {
                    ForEach(word.hanja) { hanja in
                        HanjaRow(hanja: hanja)
                    }
                }
            }
            
            if !word.senses.isEmpty {
                Section("EXAMPLES") {
                    ForEach(word.senses) { example in
                        ExampleRow(example: example)
                    }
                    
                    if word.examples.count > 5 {
                        Button { } label: {
                            HStack {
                                Text("More...")
                                
                                Spacer()
                                
                                Text("Showing 1 of \(word.examples.count)")
                                    .font(.callout)
                                    .foregroundStyle(Color.secondary)
                            }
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
        .navigationTitle(word.lemma)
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
                
                Text(hanja.englishDefinition)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
    
    private func ExampleRow(example: Example) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(example.korean)
            
            Text(example.english)
                .font(.callout)
                .foregroundStyle(Color.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    NavigationStack {
        DictionaryEntryView(
            word: DictionaryEntry(
                id: 1,
                lemma: "한국어",
                englishLemma: "Korean",
                englishDefinition: "the Korean language",
                includedHanja: [
                    HanjaEntry(
                        id: 1,
                        character:  "学",
                        englishDefinition: "to learn"
                    ),
                    HanjaEntry(
                        id: 2,
                        character:  "校",
                        englishDefinition: "to teach"
                    )
                ],
                examples: [
                    Example(
                        id: 1,
                        korean: "제가 한국어를 배우고 있습니다",
                        english: "I am learning Korean"
                    )
                ]
            )
        )
    }
}
