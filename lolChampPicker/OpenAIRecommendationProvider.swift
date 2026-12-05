//
//  OpenAIRecommendationProvider.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/5/26.
//

import Foundation

protocol RecommendationProvider {
    func recommend(_ request: RecommendationRequest) async throws -> [Recommendation]
}

enum RecommendationError: Error {
    case invalidResponse
    case http(status: Int)
    case emptyResult // nothing valid was left after checking the pool
}

enum OpenAIModel: String {
    case gpt6Luna = "gpt-6-luna"
}

enum ReasoningEffort: String {
    case off = "none"
    case low, medium, high, xhigh, max
}

struct OpenAIRecommendationProvider: RecommendationProvider {
    let apiKey: String
    let model: OpenAIModel
    let reasoningEffort: ReasoningEffort
    var session: URLSession = .shared

    func recommend(_ request: RecommendationRequest) async throws -> [Recommendation] {
        var urlRequest = URLRequest(url: URL(string: "https://api.openai.com/v1/chat/completions")!)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONSerialization.data(withJSONObject: body(for: request), options: [.sortedKeys])

        #if DEBUG
        print("PROMPT:\n\(userPrompt(for: request))")
        #endif

        let start = ContinuousClock.now
        let (data, response) = try await session.data(for: urlRequest)

        #if DEBUG
        print("⏱ took \(ContinuousClock.now - start)")
        print("RAW RESPONSE:\n\(String(data: data, encoding: .utf8) ?? "<not utf8>")")
        #endif

        guard let http = response as? HTTPURLResponse else { throw RecommendationError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw RecommendationError.http(status: http.statusCode) }

        let completion = try JSONDecoder().decode(ChatCompletion.self, from: data)
        guard let content = completion.choices.first?.message.content,
              let contentData = content.data(using: .utf8) else { throw RecommendationError.invalidResponse }

        #if DEBUG
        print("AGENT CONTENT:\n\(content)")
        #endif

        let decoded = try JSONDecoder().decode(RecommendationResponse.self, from: contentData)
        let result = decoded.recommendations(validatedAgainst: request.champPool,
                                                hasLaneOpponent: request.laneOpponent != nil)
        guard !result.isEmpty else { throw RecommendationError.emptyResult }
        return result
    }
}

private nonisolated struct ChatCompletion: Decodable {
    let choices: [Choice]
    struct Choice: Decodable { let message: Message }
    struct Message: Decodable { let content: String? }   // nil if the model refused
}

extension OpenAIRecommendationProvider {
    private func body(for request: RecommendationRequest) -> [String: Any] {
        [
            "model": model.rawValue,
            "reasoning_effort": reasoningEffort.rawValue,
            "messages": [
                ["role": "system", "content": Self.systemPrompt],
                ["role": "user", "content": userPrompt(for: request)]
            ],
            "response_format": [
                "type": "json_schema",
                "json_schema": ["name": "recommendations", "strict": true, "schema": Self.schema]
            ]
        ]
    }
    
    private static let schema: [String: Any] = [
        "type": "object",
        "properties": [
            "picks": [
                "type": "array",
                "items": [
                    "type": "object",
                    "properties": [
                        "champion_id": ["type": "string"],
                        "reasons": ["type": "array", "items": ["type": "string"]],
                        "score_comp": ["type": "integer"],
                        "score_lane": ["type": "integer"],
                        "score_team": ["type": "integer"]
                    ],
                    "required": ["champion_id", "reasons", "score_comp", "score_lane", "score_team"],
                    "additionalProperties": false
                ]
            ]
        ],
        "required": ["picks"],
        "additionalProperties": false
    ]

    private static let systemPrompt = """
        You are an expert League of Legends solo queue draft analyst.

        TASK
        Given the enemy team and the player's champion pool for one role, evaluate every pool champion for this game. Assume the player is equally skilled with every champion in the pool.

        INPUT
        You receive the role, the pool (as champion_id and name), and the revealed enemy champions. If the player marked a lane opponent, that enemy is labelled "(lane opponent)".

        HOW TO EVALUATE EACH CANDIDATE
        Score every pool champion on three separate dimensions. Each is 1-10 on the scale below. Do not combine them into one number.
        - score_lane: the matchup against the marked lane opponent, covering trading, early pressure, kill threat, and scaling. If no lane opponent is marked, set score_lane to 0.
        - score_team: the matchups against the other revealed enemy champions, covering what they do to the candidate and what the candidate does to them.
        - score_comp: overall fit with the enemy composition, covering damage profile, teamfight effectiveness, reaching targets, survivability, crowd control, and being kited.
        For jungle, consider early invades, neutral objective contests, and counterganking instead of treating the enemy jungler as a lane opponent.

        Before scoring a candidate, consider each revealed enemy champion explicitly, both what the candidate does well against it and where it is vulnerable.

        SCORING
        Use this absolute scale for each dimension:
        9-10: exceptional draft fit
        7-8: favorable
        5-6: neutral or mixed
        3-4: unfavorable
        1-2: severely countered
        Several champions may receive the same score. Never spread scores out just to separate the ranking.

        RULES
        - Assume Silver to Gold solo queue.
        - Only use enemy champions that are listed. Do not assume unrevealed picks.
        - Do not state patch numbers, win rates, or other statistics. If you are unsure about a matchup, say so in the reason and score it 5-6 instead of inventing details.
        - champion_id must match the pool list exactly. Return every pool champion exactly once.
        - Give 2-3 concise reasons per champion, most important first. Each reason must name the specific enemy champion it is about.
        """

    private func userPrompt(for request: RecommendationRequest) -> String {
        let pool = request.champPool.map { "\($0.id) (\($0.name))" }.joined(separator: ", ")
        let enemies = request.enemies.map { enemy in
            enemy == request.laneOpponent ? "\(enemy.name) (lane opponent)" : enemy.name
        }.joined(separator: ", ")
        let laneNote = request.laneOpponent == nil ? "\nNo lane opponent is marked." : ""
        return """
        Role: \(request.role.shortName)
        My pool: \(pool)
        Enemy team: \(enemies)\(laneNote)
        """
    }
}
