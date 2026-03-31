import SwiftUI
import Combine

struct LoadingView: View {
    @Binding var destination: AppDestination
    @State private var dotCount = 0

    private let timer = Timer.publish(every: 0.4, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                ProgressView()
                    .scaleEffect(1.5)

                Text("Loading" + String(repeating: ".", count: dotCount))
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .onReceive(timer) { _ in
                        dotCount = (dotCount + 1) % 4
                    }
            }
        }
        .task {
            await checkGeo()
        }
    }

    private func checkGeo() async {
        do {
            let geo = try await GeoService.fetchCountry()

            try? await Task.sleep(for: .seconds(0.5))

            withAnimation(.easeInOut(duration: 0.4)) {
                if geo.country_code == "US" {
                    destination = .main
                } else {
                    destination = .paywall
                }
            }
        } catch {
            print("Geo error: \(error)")
            withAnimation(.easeInOut(duration: 0.4)) {
                destination = .paywall
            }
        }
    }
}
