//
//  Page.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/1/26.
//

import Foundation

enum Page: Hashable, CaseIterable {
    case champSelect
    case champPool
    
    var title: String {
        switch self {
        case .champSelect: "Champion Select"
        case .champPool: "Champion Pool"
        }
    }
}
