//
//  PricesAPI.swift
//  AnotherCryptoTracker
//
//  Created by Andrew Hershey on 10/28/25.
//  Fixed to match FreeCryptoAPI live format (status:String, symbols:[...])
//

import Foundation

struct PricesAPI {
    private let baseURL = URL(string: "https://api.freecryptoapi.com/v1/")!
    private let token: String

    init() {
        guard let key = Bundle.main.infoDictionary?["FREECRYPTO_API_KEY"] as? String, !key.isEmpty else {
            fatalError("FREECRYPTO_API_KEY not found in Info.plist")
        }
        self.token = key
    }

    private func get(_ path: String, query: [URLQueryItem]? = nil) async throws -> Data {
        var comps = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        comps.queryItems = query
        guard let url = comps.url else { throw URLError(.badURL) }

        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, resp) = try await URLSession.shared.data(for: request)
        guard let http = resp as? HTTPURLResponse else { throw URLError(.badServerResponse) }

        print("Status Code:", http.statusCode)
        print("Request URL:", url.absoluteString)
        print("Raw JSON:", String(data: data, encoding: .utf8) ?? "<no data>")

        guard (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return data
    }

    // MARK: - Fetch Prices
    func fetchPrices(symbols: [String]) async throws -> [String: CryptoPrice] {
        let limited = Array(symbols.prefix(4))
        guard !limited.isEmpty else { return [:] }

        let joinedSymbols = limited.joined(separator: "+")
        let query = [URLQueryItem(name: "symbol", value: joinedSymbols)]

        let data = try await get("getData", query: query)

        struct APIResponse: Codable {
            let status: String
            let symbols: [APIItem]
        }

        struct APIItem: Codable {
            let symbol: String
            let last: String
        }

        let decoded = try JSONDecoder().decode(APIResponse.self, from: data)
        guard decoded.status.lowercased() == "success" else {
            print("API returned non-success status:", decoded.status)
            return [:]
        }

        var prices: [String: CryptoPrice] = [:]
        for item in decoded.symbols {
            if let price = Double(item.last) {
                prices[item.symbol.uppercased()] = CryptoPrice(
                    symbol: item.symbol.uppercased(),
                    price: price,
                    priceChange24h: nil,
                    timestamp: ISO8601DateFormatter().string(from: Date())
                )
            }
        }

        print("Parsed Prices:", prices)
        return prices
    }

    // MARK: - Fetch Available Symbols
    func fetchAvailableSymbols() async throws -> [CryptoListItem] {
        let data = try await get("getCryptoList", query: nil)
        let response = try JSONDecoder().decode(CryptoListResponse.self, from: data)
        return response.data ?? []
    }
}
