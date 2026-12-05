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

struct OpenAIRecommendationProvider: RecommendationProvider {
    let apiKey: String
    let model: String
    var session: URLSession = .shared

    func recommend(_ request: RecommendationRequest) async throws -> [Recommendation] {
        var urlRequest = URLRequest(url: URL(string: "https://api.openai.com/v1/chat/completions")!)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONSerialization.data(withJSONObject: body(for: request))

        let (data, response) = try await session.data(for: urlRequest)
        guard let http = response as? HTTPURLResponse else { throw RecommendationError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw RecommendationError.http(status: http.statusCode) }

        let completion = try JSONDecoder().decode(ChatCompletion.self, from: data)
        guard let content = completion.choices.first?.message.content,
              let contentData = content.data(using: .utf8) else { throw RecommendationError.invalidResponse }

        let decoded = try JSONDecoder().decode(RecommendationResponse.self, from: contentData)
        let result = decoded.recommendations(validatedAgainst: request.champPool)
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
            "model": model,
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
                        "score": ["type": "integer"],
                        "reasons": ["type": "array", "items": ["type": "string"]]
                    ],
                    "required": ["champion_id", "score", "reasons"],
                    "additionalProperties": false
                ]
            ]
        ],
        "required": ["picks"],
        "additionalProperties": false
    ]
    
    private static let systemPrompt = """
        You are an expert League of Legends draft analyst. Given the enemy team and the \
        player's champion pool for their role, rank the pool champions from best to worst pick. \
        Only return champion_id values exactly as given in the pool list. \
        score is 1-10 overall fit. Give 2-3 short reasons, most important first. \
        If a lane opponent is given, weigh that matchup more heavily than team composition.
    """

    private func userPrompt(for request: RecommendationRequest) -> String {
        let pool = request.champPool.map { "\($0.id) (\($0.name))" }.joined(separator: ", ")
        let enemies = request.enemies.map(\.name).joined(separator: ", ")
        let lane = request.laneOpponent?.name ?? "not specified"
        return """
        Role: \(request.role.shortName)
        My pool: \(pool)
        Enemy team: \(enemies)
        My lane opponent: \(lane)
        """
    }
}
