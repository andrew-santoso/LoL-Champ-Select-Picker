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
    let onMenuTap: () -> Void
    
    var matches: [Champion] { search.matches(for: query).filter { !enemyChampions.contains($0) }}
    
    @State var selection: Role = .mid
    @State private var query =  ""
    @State private var enemyChampions: [Champion?] = Array(repeating: nil, count: 5)
    @State private var editingIndex: Int? = nil
    @FocusState private var isSearchFieldFocused: Bool
    
    private var currentIndex: Int? {
        editingIndex ?? enemyChampions.firstIndex(of: nil)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                RoleBar(selection: $selection)
                EnemySlotsView(slots: enemyChampions, currentIndex: currentIndex, onSelect: select)
                if !query.isEmpty {
                    SearchResultsView(champions: matches, onPick: pick)
                } else {
                    RecommendationsView(recommendations: MockData.mockRecommendations)
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(.horizontal)
            .safeAreaInset(edge: .bottom) {
                SearchField(text: $query, isFocused: $isSearchFieldFocused)
            }
            .navigationTitle("Champ Select")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                HamburgerMenuButton {
                    isSearchFieldFocused = false
                    onMenuTap()
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("New Game") {
                        // TODO: Finish later
                    }
                }
            }
        }
    }
    
    private func select(slot index: Int) {
        editingIndex = index
        query = ""
        isSearchFieldFocused = true
    }
    
    private func pick(_ champion: Champion) {
        guard let index = currentIndex else { return } // all five filled
        enemyChampions[index] = champion
        editingIndex = nil
        query = ""
        isSearchFieldFocused = enemyChampions.contains(nil)
    }
}
