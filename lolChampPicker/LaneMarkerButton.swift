//
//  LaneMarkerButton.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/4/26.
//

import SwiftUI

struct LaneMarkerButton: View {
    
    let isOn: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "scope")
                .foregroundStyle(isOn ? Color.red : Color.secondary.opacity(0.5))
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
