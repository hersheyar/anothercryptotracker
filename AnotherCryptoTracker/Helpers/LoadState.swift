//
//  LoadState.swift
//  AnotherCryptoTracker
//
//  Created by Andrew Hershey on 11/1/25.
//

import Foundation

enum LoadState: Equatable {
    case idle
    case loading
    case loaded
    case failed(String)
}
