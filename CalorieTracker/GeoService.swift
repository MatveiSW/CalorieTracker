import Foundation

struct GeoResponse: Decodable {
    let country_code: String
    let country: String
}

final class GeoService {
    static func fetchCountry() async throws -> GeoResponse {
        let url = URL(string: "https://ipwho.is/")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(GeoResponse.self, from: data)
        print("🌍 Country: \(response.country) (\(response.country_code))")
        return response
    }
}
