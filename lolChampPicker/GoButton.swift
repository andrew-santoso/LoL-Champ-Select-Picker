//
//  GoButton.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/5/26.
//

import SwiftUI

struct GoButton: View {
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text("Go").opacity(isLoading ? 0 : 1)
                if isLoading { ProgressView().tint(.white) }
            }
            .font(.title2.bold())
            .frame(maxWidth: .infinity, minHeight: 56)
        }
        .buttonStyle(.borderedProminent)
        .tint(.green)
        .disabled(isLoading)
    }
}
