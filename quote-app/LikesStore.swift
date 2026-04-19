import Foundation
import Combine

@MainActor
final class LikesStore: ObservableObject {
    @Published private(set) var liked: [Quote] = []

    private let defaultsKey = "liked.quotes.store"

    init() {
        load()
    }

    func isLiked(_ quote: Quote) -> Bool {
        liked.contains(quote)
    }

    func toggleLike(_ quote: Quote) {
        if let idx = liked.firstIndex(of: quote) {
            liked.remove(at: idx)
        } else {
            liked.append(quote)
        }
        persist()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: defaultsKey) else { return }
        do {
            let decoded = try JSONDecoder().decode([Quote].self, from: data)
            self.liked = decoded
        } catch {
            print("Failed to decode likes: \(error)")
        }
    }

    private func persist() {
        do {
            let data = try JSONEncoder().encode(liked)
            UserDefaults.standard.set(data, forKey: defaultsKey)
        } catch {
            print("Failed to encode likes: \(error)")
        }
    }
}

