import Foundation

struct Quote: Codable, Hashable {
    let id: Int
    let content: String
    let author: String

    // Equality & hashing by id so the same quote is recognized across fetches
    static func == (lhs: Quote, rhs: Quote) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// Models for the DummyJSON Quotes API response
// Docs: https://dummyjson.com/docs/quotes
// Example endpoint: https://dummyjson.com/quotes?limit=10&skip=0
struct DummyJSONQuotesResponse: Codable {
    let quotes: [DummyQuoteItem]
    let total: Int
    let skip: Int
    let limit: Int
}

struct DummyQuoteItem: Codable {
    let id: Int
    let quote: String
    let author: String
}

extension Quote {
    init(from apiItem: DummyQuoteItem) {
        self.id = apiItem.id
        self.content = apiItem.quote
        self.author = apiItem.author
    }
}
