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
        let reasons: [String]
        let scoreComp: Int   // overall fit with the enemy composition, 1-10
        let scoreLane: Int   // lane matchup, 1-10 (0 when no lane opponent is marked)
        let scoreTeam: Int   // matchups against the other enemies, 1-10

        enum CodingKeys: String, CodingKey {
            case championID = "champion_id"
            case reasons
            case scoreComp = "score_comp"
            case scoreLane = "score_lane"
            case scoreTeam = "score_team"
        }

        /// The weighting lives here, in code, instead of in the prompt.
        /// Lane 40% / team 40% / composition 20%; with no lane opponent, team 60% / composition 40%.
        func overall(hasLaneOpponent: Bool) -> Double {
            if hasLaneOpponent {
                return 0.4 * Double(scoreLane) + 0.4 * Double(scoreTeam) + 0.2 * Double(scoreComp)
            } else {
                return 0.6 * Double(scoreTeam) + 0.4 * Double(scoreComp)
            }
        }
    }
}

extension RecommendationResponse {
    func recommendations(validatedAgainst pool: [Champion], hasLaneOpponent: Bool) -> [Recommendation] {
        // Look champions up by normalized id AND name, so "Chogath", "ChoGath" and
        // "Cho'Gath" (the agent sometimes returns the display name) all resolve to the same champion.
        let byKey = Dictionary(pool.flatMap { [($0.id.searchKey, $0), ($0.name.searchKey, $0)] },
                               uniquingKeysWith: { first, _ in first })

        // Drop invented champions and duplicates, and compute each overall score.
        var seen = Set<String>()
        let valid: [(champion: Champion, pick: Pick, overall: Double)] = picks.compactMap { pick in
            guard let champion = byKey[pick.championID.searchKey], // invented or not in pool
                  !seen.contains(champion.id) else { return nil }  // duplicate
            seen.insert(champion.id)
            return (champion, pick, pick.overall(hasLaneOpponent: hasLaneOpponent))
        }

        // Best first. Ties keep the order the agent returned them in.
        return valid.enumerated()
            .sorted { a, b in
                a.element.overall != b.element.overall
                    ? a.element.overall > b.element.overall
                    : a.offset < b.offset
            }
            .map { _, item in
                Recommendation(id: item.champion.id,
                               name: item.champion.name,
                               score: min(max(Int(item.overall.rounded()), 1), 10),
                               reasons: item.pick.reasons)
            }
    }
}
