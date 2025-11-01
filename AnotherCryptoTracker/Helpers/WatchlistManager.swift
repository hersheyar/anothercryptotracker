//
//  WatchlistManager.swift
//  AnotherCryptoTracker
//
//  Created by Andrew Hershey on 10/28/25.
//

import Foundation

enum WatchlistManager {
    private static let key = "watchlistSymbols"
    private static let maxSymbols = 4
    
    static func load() -> [String] {
        UserDefaults.standard.stringArray(forKey: key) ?? []
    }
    
    static func save(_ symbols: [String]) {
        let limited = Array(symbols.prefix(maxSymbols))
        UserDefaults.standard.set(limited, forKey: key)
    }
    
    static func add(_ symbol: String) {
        var current = load()
        guard !current.contains(symbol.uppercased()) else { return }
        current.append(symbol.uppercased())
        save(current)
    }
    
    static func remove(_ symbol: String) {
        var current = load()
        current.removeAll { $0 == symbol.uppercased() }
        save(current)
    }
    
    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
