//
//  Mapping.swift
//  AnotherCryptoTracker
//
//  Created by Andrew Hershey on 10/28/25.
//

import CoreData

// MARK: - Core Data <-> DTO mapping

func makeDTOs(from holdings: [Holding], currentPrices: (String) -> (Double, Date?)?) -> [HoldingDTO] {
    holdings.compactMap { h in
        guard let symbol = h.symbol, let buyAt = h.buyAt else { return nil }
        let cur = currentPrices(symbol)
        return HoldingDTO(
            symbol: symbol,
            buyPrice: h.buyPrice,
            buyAtISO: HoldingDTO.iso(buyAt),
            currentPrice: cur?.0,
            currentAtISO: cur?.1.map { HoldingDTO.iso($0) },
            note: h.note
        )
    }
}

func upsertHolding(from dto: HoldingDTO, in ctx: NSManagedObjectContext) {
    // Merge key: symbol + buyAtISO
    let req: NSFetchRequest<Holding> = Holding.fetchRequest()
    req.predicate = NSPredicate(format: "symbol == %@ AND buyAt == %@", dto.symbol,
                                ISO8601DateFormatter().date(from: dto.buyAtISO) as NSDate? ?? NSDate())
    req.fetchLimit = 1
    
    let existing = (try? ctx.fetch(req))?.first
    let h = existing ?? Holding(context: ctx)
    
    h.id = h.id ?? UUID() as NSUUID as UUID
    h.symbol = dto.symbol
    h.buyPrice = dto.buyPrice
    h.buyAt = ISO8601DateFormatter().date(from: dto.buyAtISO)
    h.note = dto.note
}
