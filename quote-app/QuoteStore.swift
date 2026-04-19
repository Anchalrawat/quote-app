import Foundation
import Combine

@MainActor
final class QuoteStore: ObservableObject {
    @Published private(set) var quotes: [Quote] = []
    @Published private(set) var currentIndex: Int = 0

    private let service: QuoteServicing
    private var page: Int = 1
    private let limit: Int = 10
    private var isFetching = false

    init(service: QuoteServicing = QuoteService()) {
        self.service = service
    }

    func loadInitial() async {
        guard quotes.isEmpty else { return }
        await fetchMoreIfNeeded(force: true)
    }

    func currentQuote() -> Quote? {
        guard currentIndex < quotes.count else { return nil }
        return quotes[currentIndex]
    }

    func advance(direction: Int) async {
        // direction: -1 for left, +1 for right; we'll clamp within bounds
        let newIndex = max(0, min(currentIndex + direction, quotes.count - 1))
        guard newIndex != currentIndex else { return }
        currentIndex = newIndex

        // Prefetch after the 9th quote (index 8) and each time we cross another block of 10
        if currentIndex >= quotes.count - 2 { // safety to avoid empty tail
            await fetchMoreIfNeeded(force: false)
        } else if (currentIndex + 1) % 9 == 0 { // after 9th, 18th, 27th, ... (1-based)
            await fetchMoreIfNeeded(force: false)
        }
    }

    private func fetchMoreIfNeeded(force: Bool) async {
        guard !isFetching else { return }
        if !force {
            // If we still have enough quotes ahead, skip
            if quotes.count - currentIndex > 2 { return }
        }
        isFetching = true
        defer { isFetching = false }
        do {
            let newQuotes = try await service.fetchQuotes(page: page, limit: limit)
            page += 1
            quotes.append(contentsOf: newQuotes)
        } catch {
            print("Failed to fetch quotes: \(error)")
        }
    }
}

