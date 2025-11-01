//
//  CryptoModels.swift
//  AnotherCryptoTracker
//
//  Created by Andrew Hershey on 10/28/25.
//

import Foundation

// MARK: - /getData Response
struct GetDataResponse: Codable {
    let status: String
    let symbols: [GetDataItem]
}

struct GetDataItem: Codable {
    let symbol: String
    let last: String
}

// MARK: - /getCryptoList Response
struct CryptoListResponse: Codable {
    let data: [CryptoListItem]?
    let error: String?
}

struct CryptoListItem: Codable, Identifiable {
    let id = UUID()
    let symbol: String
    let name: String
    let rank: Int?
}

// MARK: - Internal Price Model
struct CryptoPrice: Codable, Hashable {
    let symbol: String
    let price: Double
    let priceChange24h: Double?
    let timestamp: String?
}
