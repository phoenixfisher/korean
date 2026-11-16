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
        Text(hanja.character)
    }
}
