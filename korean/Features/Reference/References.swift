//
//  References.swift
//  korean
//
//  Created by Phoenix Fisher on 12/5/26.
//

import SwiftUI

enum References: CaseIterable, Identifiable {
    var id: Self { self }
    
    case topik
    case hanja
    case hangeul
    case partsOfSpeech
    case topics
    case tips
    
    var displayName: String {
        switch self {
        case .topik: "TOPIK"
        case .hanja: "Hanja"
        case .hangeul: "Hangeul"
        case .partsOfSpeech: "Parts Of Speech"
        case .topics: "Topics"
        case .tips: "Tips"
        }
    }
    
    @ViewBuilder
    var view: some View {
        switch self {
        case .topik: PlaceholderReferenceView()
        case .hanja: PlaceholderReferenceView()
        case .hangeul: PlaceholderReferenceView()
        case .partsOfSpeech: PlaceholderReferenceView()
        case .topics: PlaceholderReferenceView()
        case .tips: PlaceholderReferenceView()
        }
    }
}
