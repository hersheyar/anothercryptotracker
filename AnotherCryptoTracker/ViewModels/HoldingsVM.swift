//
//  HoldingsVM.swift
//  AnotherCryptoTracker
//
//  Created by Andrew Hershey on 10/28/25.
//

import Foundation
import CoreData
import SwiftUI

@MainActor
final class HoldingsVM: ObservableObject {
    static let shared = HoldingsVM()

    @Published var holdings: [Holding] = []
    @Published var currentPrices: [String: CryptoPrice] = [:]

    private let context = PersistenceController.shared.container.viewContext
    private let api = PricesAPI()

    // MARK: Fetch & Save

    func loadHoldings() {
        let request: NSFetchRequest<Holding> = Holding.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Holding.buyAt, ascending: false)]
        do {
            holdings = try context.fetch(request)
            print("Fetched \(holdings.count) holdings")
        } catch {
            print("Failed to fetch holdings:", error)
        }
    }

    func addHolding(symbol: String, buyPrice: Double, note: String?) {
        let new = Holding(context: context)
        new.id = UUID()
        new.symbol = symbol
        new.buyAt = Date()
        new.buyPrice = buyPrice
        new.note = note
        saveContext()
        loadHoldings()
    }

    func deleteHolding(_ holding: Holding) {
        context.delete(holding)
        saveContext()
        loadHoldings()
    }

    private func saveContext() {
        do {
            try context.save()
        } catch {
            print("Failed to save:", error)
        }
    }

    // MARK: Live Prices

    func refreshPrices() async {
        let symbols = holdings.compactMap { $0.symbol?.uppercased() }.unique()
        guard !symbols.isEmpty else { return }
        do {
            let prices = try await api.fetchPrices(symbols: symbols)
            await MainActor.run {
                self.currentPrices = prices
            }
        } catch {
            print("Failed to fetch prices:", error)
        }
    }

    func currentPrice(for symbol: String) -> Double? {
        currentPrices[symbol.uppercased()]?.price
    }

    func percentChange(for holding: Holding) -> Double? {
        guard let sym = holding.symbol,
              let price = currentPrices[sym.uppercased()]?.price else { return nil }
        return ((price - holding.buyPrice) / holding.buyPrice) * 100
    }

    func delta(for holding: Holding) -> Double? {
        guard let sym = holding.symbol,
              let price = currentPrices[sym.uppercased()]?.price else { return nil }
        return price - holding.buyPrice
    }
}

extension Array where Element: Hashable {
    func unique() -> [Element] {
        Array(Set(self))
    }
}
