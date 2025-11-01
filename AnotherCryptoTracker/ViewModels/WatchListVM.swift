//
//  WatchListVM.swift
//  AnotherCryptoTracker
//
//  Created by Andrew Hershey on 11/1/25.
//

import Foundation
import SwiftUI

@MainActor
final class WatchlistVM: ObservableObject {
    @Published var symbols: [String] = []
    @Published var inputText: String = ""
    
    private let maxSymbols = 4
    
    init() {
        loadSymbols()
    }
    
    func loadSymbols() {
        symbols = WatchlistManager.load()
    }
    
    func addSymbol(_ symbol: String) {
        let cleaned = symbol.uppercased().trimmingCharacters(in: .whitespaces)
        guard !cleaned.isEmpty else { return }
        guard symbols.count < maxSymbols else { return }
        guard !symbols.contains(cleaned) else { return }
        
        WatchlistManager.add(cleaned)
        loadSymbols()
        inputText = ""
    }
    
    func removeSymbol(_ symbol: String) {
        WatchlistManager.remove(symbol)
        loadSymbols()
    }
    
    func clearAll() {
        WatchlistManager.clear()
        loadSymbols()
    }
}
