//
//  lolChampPickerTests.swift
//  lolChampPickerTests
//
//  Created by Andrew Santoso on 11/11/26.
//

import Testing
@testable import lolChampPicker

struct lolChampPickerTests {

    @Test func loadsAllChampions() {
        let champions = BundledChampionRepository().allChampions()
        #expect(champions.count == 173)
    }
}
