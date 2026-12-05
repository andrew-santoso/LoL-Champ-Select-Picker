//
//  RecommendationRow.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/12/26.
//

import SwiftUI

struct RecommendationRow: View {
    
    let recommendation: Recommendation
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(recommendation.id)
                .resizable()
                .scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(.circle)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(recommendation.name).font(.headline)
                    Spacer()
                    Text("\(recommendation.score)/10")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                ForEach(recommendation.reasons.indices, id: \.self) { index in
                    Text("• \(recommendation.reasons[index])")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
