//
//  SlotView.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/11/26.
//

import SwiftUI

struct SlotView: View {
    
    let champion: Champion?
    let isCurrent: Bool
    let action: () -> Void
    
    @ScaledMetric var size: CGFloat = 46
        
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                circle
                Text(champion?.name ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder
    private var ring: some View {
        if isCurrent {
            Circle().strokeBorder(Color.accentColor, lineWidth: 2)
        } else if champion?.name != nil {
            Circle().strokeBorder(Color.accentColor.opacity(0.4), lineWidth: 0.5)
        } else {
            Circle().strokeBorder(Color.secondary, style: StrokeStyle(lineWidth: 1, dash: [4]))
        }
    }
    
    private var circle: some View {
        Circle()
            .fill(champion == nil ? Color.clear : Color.accentColor.opacity(0.15))
            .frame(width: size, height: size)
            .overlay {
                if let champion {
                    Image(champion.id)
                        .resizable()
                        .scaledToFill()
                        .clipShape(.circle)
                }
            }
            .overlay { ring }
    }
}
