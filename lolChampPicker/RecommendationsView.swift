//
//  RecommendationsView.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/12/26.
//

import SwiftUI

struct RecommendationsView: View {
    
    let state: RecommendationState
    let canRun: Bool
    let onGo: () -> Void
    
    var body: some View {
        switch state {
        case .idle:
            GoButton(isLoading: false, action: onGo).disabled(!canRun)
        case .loading:
            GoButton(isLoading: true, action: onGo)
        case .loaded(let recommendations):
            list(recommendations)
        case .failed(let message):
            VStack(spacing: 12) {
                Text(message).foregroundStyle(.secondary)
                GoButton(isLoading: false, action: onGo)
            }
        }
    }
    
    private func list(_ recommendations: [Recommendation]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recommended Champs")
            ForEach(recommendations) { recommendation in
                RecommendationRow(recommendation: recommendation)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.quaternary, in: .rect(cornerRadius: 12))
    }
}
