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
                    ForEach(word.senses) { sense in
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
            word: DictionaryEntry(
                id: 1,
                lemma: "한국어",
                partOfSpeech: "명사",
                vocabularyLevel: nil,
                origin: "韓國語",
                pronunciation: "한ː구거",
                audioURL: nil,
                senses: [
                    DictionarySense(
                        id: 1,
                        number: 1,
                        englishLemma: "Korean language",
                        koreanDefinition: "한국인이 사용하는 언어.",
                        englishDefinition: "The language used by Korean people.",
                        examples: [
                            Example(
                                id: 1,
                                korean: "제가 한국어를 배우고 있습니다.",
                                english: "I am learning Korean."
                            )
                        ]
                    )
                ],
                hanja: [],
                wordForms: nil,
                note: nil
            )
        )
    }
}
