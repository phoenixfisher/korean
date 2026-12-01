//
//  HanjaView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/16/26.
//

import SwiftUI

struct HanjaView: View {
    let hanja: HanjaEntry
    
    var body: some View {
        List {
            Section {
                LabeledContent("훈음", value: hanja.koreanHuneum)
            } header: {
                HStack {
                    Text(hanja.character)
                        .font(.largeTitle)
                    
                    Text(hanja.reading)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(.primary)
            }

            if let englishDefinition = hanja.englishDefinition,
               !englishDefinition.isEmpty {
                Section("ENGLISH") {
                    Text(englishDefinition)
                }
            }
        }
        .listStyle(.grouped)
        .navigationTitle(hanja.character)
    }
}
