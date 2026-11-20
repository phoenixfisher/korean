//
//  EntryNavigationLabelView.swift
//  korean
//
//  Created by Phoenix Fisher on 11/19/26.
//

import SwiftUI

struct EntryNavLabelView: View {
    let entry: DictionaryEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(entry.lemma)
                .font(.headline)
            
            if let englishLemma = entry.englishLemma, !englishLemma.isEmpty {
                Text(englishLemma)
                    .font(.subheadline)
                    .fontWeight(.medium)
            } else {
                Text(entry.englishDefinition)
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
