//
//  String+SearchKey.swift
//  lolChampPicker
//
//  Created by Andrew Santoso on 11/13/26.
//

import Foundation

extension String {
    nonisolated var searchKey: String {
        lowercased().filter { $0.isLetter || $0.isNumber }
    }
}
