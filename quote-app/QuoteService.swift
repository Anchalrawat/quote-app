import Foundation

protocol QuoteServicing {
    func fetchQuotes(page: Int, limit: Int) async throws -> [Quote]
}

final class QuoteService: QuoteServicing {
    private let baseURL = URL(string: "https://dummyjson.com")!

    // We keep the same paging signature (page, limit) used by QuoteStore,
    // but DummyJSON uses limit & skip. Compute skip = (page - 1) * limit.
    func fetchQuotes(page: Int, limit: Int) async throws -> [Quote] {
        let skip = max(0, (page - 1) * limit)
        var components = URLComponents(url: baseURL.appendingPathComponent("quotes"), resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "skip", value: String(skip))
        ]
        guard let url = components.url else { throw URLError(.badURL) }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        let decoded = try JSONDecoder().decode(DummyJSONQuotesResponse.self, from: data)
        return decoded.quotes.map(Quote.init(from:))
    }
}
