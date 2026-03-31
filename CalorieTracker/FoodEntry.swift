import Foundation

struct FoodEntry: Identifiable, Codable {
    var id = UUID()
    var name: String
    var calories: Int
}

enum FoodStorage {
    private static let key = "foodEntries"

    static func load() -> [FoodEntry] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let entries = try? JSONDecoder().decode([FoodEntry].self, from: data)
        else { return [] }
        return entries
    }

    static func save(_ entries: [FoodEntry]) {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
