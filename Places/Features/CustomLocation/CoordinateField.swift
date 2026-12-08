//
//  CoordinateField.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import SwiftUI

/// A labeled text field for one coordinate, showing its valid range as placeholder.
struct CoordinateField: View {
    let title: LocalizedStringResource
    let range: ClosedRange<Double>
    @Binding var text: String

    var body: some View {
        LabeledContent {
            TextField(text: $text, prompt: Text("\(Int(range.lowerBound)) to \(Int(range.upperBound))")) {
                Text(title)
            }
            .multilineTextAlignment(.trailing)
            // decimalPad has no minus sign, which western and southern coordinates need.
            .keyboardType(.numbersAndPunctuation)
            .autocorrectionDisabled()
            .accessibilityLabel(Text(title)) // with a prompt, the title alone is not exposed
        } label: {
            Text(title)
                .accessibilityHidden(true) // the field already carries this label
        }
        .frame(minHeight: 48)
    }
}
