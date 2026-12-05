//
//  RootView.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/11/26.
//

import SwiftUI
import SwiftData

@main
struct RootView: App {
    
    private let search: ChampionSearch
    private let champPoolStore: ChampPoolStore
    private let container: ModelContainer
    private let champSelectModel: ChampSelectModel
    private let recommendationModel: RecommendationModel
    
    init() {
        let repository = BundledChampionRepository()
        let champions = repository.allChampions()
        
        search = ChampionSearch(
            champions: repository.allChampions(),
            aliases: repository.allAliases()
        )
        
        let container = try! ModelContainer(for: ChampionPoolEntry.self)
        self.container = container
    
        champPoolStore = ChampPoolStore(context: container.mainContext, champions: champions)
        champSelectModel = ChampSelectModel()
        
        recommendationModel = RecommendationModel(provider: OpenAIRecommendationProvider(
            apiKey: Secrets.openAIKey,
            model: .gpt6Luna,
            reasoningEffort: .low
        ))
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView(
                search: search,
                champPoolStore: champPoolStore,
                champSelectModel: champSelectModel,
                recommendationModel: recommendationModel
            )
        }
    }
}
