//
//  RecommendationModel.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/5/26.
//

import Foundation

enum RecommendationState {
    case idle
    case loading
    case loaded([Recommendation])
    case failed(String)
}

@Observable
final class RecommendationModel {
    private(set) var state: RecommendationState = .idle
    
    private let provider: any RecommendationProvider
    private var task: Task<Void, Never>?
    
    init(provider: any RecommendationProvider) {
        self.provider = provider
    }
    
    func run(_ request: RecommendationRequest) {
        task?.cancel() // new press replaces any in-flight call
        
        state = .loading
        task = Task {
            do {
                let result = try await provider.recommend(request)
                guard !Task.isCancelled else { return }
                state = .loaded(result)
            } catch {
                guard !Task.isCancelled else { return } // cancelled on purpose - not an error
                state = .failed(message(for: error))
            }
        }
    }
    
    func reset() {
        task?.cancel()
        task = nil
        state = .idle
    }
    
    private func message(for error: Error) -> String {
        switch error {
        case RecommendationError.http(let status):
            return "The server returned an error (\(status))."
        case RecommendationError.emptyResult:
            return "The agent didn't return any champions from your pool."
        case is URLError:
            return "Couldn't reach the server. Check your connection."
        default:
            return "Something went wrong."
        }
    }
}
