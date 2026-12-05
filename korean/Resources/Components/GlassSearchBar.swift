//
//  GlassSearchBar.swift
//  korean
//
//  Created by Phoenix Fisher on 11/17/26.
//

import SwiftUI

struct GlassSearchBar: View {
    @Binding var text: String
    var placeholder: String = "Search"
    var isFocused: FocusState<Bool>.Binding
    @State private var selection: TextSelection?

    var body: some View {
        GlassEffectContainer {
            HStack(spacing: 10) {
                Button {
                    isFocused.wrappedValue = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .fontWeight(.medium)
                        
                        TextField(placeholder, text: $text, selection: $selection)
                            .focused(isFocused)
                            .submitLabel(.done)
                            .autocorrectionDisabled()
                            .fixedSize(horizontal: !isFocused.wrappedValue && text.isEmpty, vertical: false)
                            .onChange(of: isFocused.wrappedValue) { _, focused in
                                guard focused, !text.isEmpty else { return }
                                
                                selection = TextSelection(range: text.startIndex..<text.endIndex)
                            }
                        
                        if !text.isEmpty {
                            Button {
                                text = ""
                                isFocused.wrappedValue = true
                                selection = nil
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.primary)
                            }
                            .accessibilityLabel("Clear search")
                        }
                    }
                    .frame(height: 44)
                    .padding(.horizontal, 14)
                    .contentShape(.interaction, Capsule())
                    .glassEffect(.regular.interactive(), in: .capsule)
                }
                .buttonStyle(.plain)
                
                if isFocused.wrappedValue || !text.isEmpty {
                    Button {
                        text = ""
                        isFocused.wrappedValue = false
                        selection = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .foregroundStyle(Color.primary)
                    }
                    .frame(width: 44, height: 44)
                    .glassEffect(.regular.interactive(), in: .circle)
                    .accessibilityLabel("Cancel search")
                }
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.smooth(duration: 0.5), value: isFocused.wrappedValue)
    }
}

#Preview {
    @Previewable @State var searchText = ""
    @Previewable @FocusState var isFocused: Bool

    GlassSearchBar(
        text: $searchText,
        isFocused: $isFocused
    )
    .padding()
}
