//
//  RecommendationRequest.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 12/4/26.
//

import Foundation

struct RecommendationRequest {
    let role: Role
    let champPool: [Champion] // my champs for this role
    let enemies: [Champion] // every filled enemy slot including the lane opponent
    let laneOpponent: Champion? // one of 'enemies' or nil if none is marked
}
