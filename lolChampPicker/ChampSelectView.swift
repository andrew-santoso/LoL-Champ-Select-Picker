//
//  ChampSelectView.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/11/26.
//

import SwiftUI

// TODO: Remove
class MockData {
    static let mockEnemySlotsNames: [String] = ["Lee Sin", "Leona", "Kennen", "", ""]
    static let mockRecommendations: [Recommendation] = [
        Recommendation(id: "Ahri", name: "Ahri", score: 3,
                       reasons: ["Counters Zed", "Good vs Lee Sin"]),
        Recommendation(id: "Orianna", name: "Orianna", score: 1,
                       reasons: ["Safe vs Kennen"]),
        Recommendation(id: "Syndra", name: "Syndra", score: -1,
                       reasons: ["Hard to play vs Leona"])
    ]
}

struct ChampSelectView: View {
    
    let search: ChampionSearch
    @Bindable var champSelectModel: ChampSelectModel
    let champPoolStore: ChampPoolStore
    let recommendationModel: RecommendationModel
    let onMenuTap: () -> Void
    
    var matches: [Champion] { search.matches(for: query).filter { !champSelectModel.enemyChampions.contains($0) }}
    
    @State private var query =  ""
    @FocusState private var isSearchFieldFocused: Bool
    
    private var enemies: [Champion] {
        champSelectModel.enemyChampions.compactMap { $0 }
    }
    
    private var pool: [Champion] {
        champPoolStore.champions(for: champSelectModel.selectedRole)
    }
    
    private var canRun: Bool {
        !enemies.isEmpty && !pool.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                RoleBar(selection: $champSelectModel.selectedRole)
                
                EnemySlotsView(
                    slots: champSelectModel.enemyChampions,
                    currentIndex: champSelectModel.currentIndex,
                    laneOpponentIndex: champSelectModel.laneOpponentIndex,
                    onSelect: select) { index in
                        champSelectModel.toggleLaneOpponent(slot: index)
                    }
                
                if !query.isEmpty {
                    SearchResultsView(champions: matches, onPick: pick)
                } else {
                    RecommendationsView(
                        state: recommendationModel.state,
                        canRun: canRun,
                        onGo: go
                    )
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(.horizontal)
            .safeAreaInset(edge: .bottom) {
                SearchField(text: $query, isFocused: $isSearchFieldFocused)
            }
            .navigationTitle("Champ Select")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: champSelectModel.enemyChampions) { recommendationModel.reset() }
            .onChange(of: champSelectModel.laneOpponentIndex) { recommendationModel.reset() }
            .onChange(of: champSelectModel.selectedRole) { recommendationModel.reset() }
            .toolbar {
                HamburgerMenuButton {
                    isSearchFieldFocused = false
                    onMenuTap()
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("New Game") {
                        champSelectModel.reset()
                        query = ""
                        isSearchFieldFocused = true
                    }
                }
            }
        }
    }

    private func go() {
        let laneOpponent = champSelectModel.laneOpponentIndex
            .flatMap { champSelectModel.enemyChampions[$0] }
        recommendationModel.run(RecommendationRequest(
            role: champSelectModel.selectedRole,
            champPool: pool,
            enemies: enemies,
            laneOpponent: laneOpponent
        ))
    }
    
    private func select(slot index: Int) {
        champSelectModel.select(slot: index)
        query = ""
        isSearchFieldFocused = true
    }
    
    private func pick(_ champion: Champion) {
        champSelectModel.pick(champion)
        query = ""
        isSearchFieldFocused = champSelectModel.enemyChampions.contains(nil)
    }
}
