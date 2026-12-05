//
//  StudyModeView.swift
//  korean
//
//  Created by Phoenix Fisher on 12/5/26.
//

import SwiftUI

struct StudyModeView: View {
    let mode: StudyMode?
    private var studyText: String {
        if let mode {
            return "Continue Studying \(mode.displayName)"
        } else {
            return "Start Studying"
        }
    }
    
    var body: some View {
        Text(studyText)
    }
}
