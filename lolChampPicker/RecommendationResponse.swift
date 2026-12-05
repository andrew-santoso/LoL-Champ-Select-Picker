//
//  RecommendationResponse.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/4/26.
//

import Foundation

nonisolated struct RecommendationResponse: Codable {
    let picks: [Pick]

    nonisolated struct Pick: Codable {
        let championID: String
        let score: Int
        let reasons: [String]

        enum CodingKeys: String, CodingKey {
            case championID = "champion_id"
            case score
            case reasons
        }
    }
}

extension RecommendationResponse {
    func recommendations(validatedAgainst pool: [Champion]) -> [Recommendation] {
        // Create dictionary of picks in the agent response to Champion structs
        let byID = Dictionary(pool.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        
        // Make sure there are no duplicates in the AI agent response
        var seen = Set<String>()
        return picks.compactMap { pick in
            guard let champion = byID[pick.championID], // invented or not in pool
                    !seen.contains(champion.id) else { return nil } // not a duplicate
            seen.insert(champion.id)
            return Recommendation(id: champion.id,
                                  name: champion.name,
                                  score: pick.score,
                                  reasons: pick.reasons)
        }
    }
}
