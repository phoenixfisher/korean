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
        }
        .listStyle(.grouped)
        .navigationTitle(hanja.character)
    }
}
