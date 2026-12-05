//
//  MockRecommendationProvider.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/5/26.
//

import Foundation

struct MockRecommendationProvider: RecommendationProvider {
    var delay: Duration = .seconds(2)
    var shouldFail = false

    func recommend(_ request: RecommendationRequest) async throws -> [Recommendation] {
        try await Task.sleep(for: delay)            // pretend to be the network
        if shouldFail { throw RecommendationError.http(status: 500) }
        guard !request.champPool.isEmpty else { throw RecommendationError.emptyResult }

        let lane = request.laneOpponent?.name ?? "the enemy team"
        return request.champPool.enumerated().map { index, champion in
            Recommendation(id: champion.id,
                           name: champion.name,
                           score: max(9 - index * 2, 1),
                           reasons: ["Mock reason: \(champion.name) vs \(lane)",
                                     "Second mock reason"])
        }
    }
}
