import SwiftUI

enum SubscriptionPlan: String, CaseIterable {
    case monthly = "monthly"
    case yearly = "yearly"

    var title: String {
        switch self {
        case .monthly: return "1 Month"
        case .yearly: return "1 Year"
        }
    }

    var priceValue: Double {
        switch self {
        case .monthly: return 4.99
        case .yearly: return 29.99
        }
    }

    var priceFormatted: String {
        String(format: "$%.2f", priceValue)
    }

    var subtitle: String {
        switch self {
        case .monthly: return "per month"
        case .yearly: return "$2.50/mo • Save 50%"
        }
    }
}

struct PaywallView: View {
    @State private var selectedPlan: SubscriptionPlan = .yearly
    @State private var purchasedPlan: SubscriptionPlan? = {
        guard let raw = UserDefaults.standard.string(forKey: "subscribedPlan") else { return nil }
        return SubscriptionPlan(rawValue: raw)
    }()
    @State private var animatePlans = false

    private var canUpgrade: Bool {
        guard let purchased = purchasedPlan else { return false }
        return selectedPlan.priceValue > purchased.priceValue
    }

    private var upgradePrice: Double {
        guard let purchased = purchasedPlan else { return 0 }
        return selectedPlan.priceValue - purchased.priceValue
    }

    private var buttonTitle: String {
        if let purchased = purchasedPlan {
            if selectedPlan == purchased {
                return "Subscribed ✓"
            } else if canUpgrade {
                return "Upgrade for \(String(format: "$%.2f", upgradePrice))"
            } else {
                return "Already on a higher plan"
            }
        }
        return "Subscribe"
    }

    private var buttonDisabled: Bool {
        guard let purchased = purchasedPlan else { return false }
        return selectedPlan == purchased || selectedPlan.priceValue <= purchased.priceValue
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(
                    colors: [Color.blue.opacity(0.15), Color.purple.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: geo.size.height * 0.03) {
                        Spacer()
                            .frame(height: geo.size.height * 0.05)

                        Image(systemName: "flame.fill")
                            .font(.system(size: geo.size.width * 0.15))
                            .foregroundStyle(.orange.gradient)

                        Text("CalorieTracker Pro")
                            .font(.largeTitle.bold())

                        Text("Track your nutrition and reach your goals")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        VStack(spacing: 12) {
                            ForEach(SubscriptionPlan.allCases, id: \.self) { plan in
                                PlanCard(
                                    plan: plan,
                                    isSelected: selectedPlan == plan,
                                    isPurchased: purchasedPlan == plan
                                )
                                .onTapGesture {
                                    withAnimation(.spring(response: 0.3)) {
                                        selectedPlan = plan
                                    }
                                }
                                .opacity(animatePlans ? 1 : 0)
                                .offset(y: animatePlans ? 0 : 20)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)

                        Button {
                            withAnimation(.spring(response: 0.4)) {
                                purchasedPlan = selectedPlan
                                UserDefaults.standard.set(selectedPlan.rawValue, forKey: "subscribedPlan")
                            }
                        } label: {
                            Text(buttonTitle)
                                .font(.title3.bold())
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    buttonDisabled
                                        ? Color.green
                                        : Color.blue,
                                    in: RoundedRectangle(cornerRadius: 16)
                                )
                        }
                        .disabled(buttonDisabled)
                        .padding(.horizontal)
                        .padding(.top, 8)
                        .animation(.easeInOut(duration: 0.2), value: buttonTitle)

                        if let purchased = purchasedPlan {
                            Text("Your \(purchased.title) plan is active")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        Spacer()
                    }
                    .frame(minHeight: geo.size.height)
                }
                .scrollIndicators(.hidden)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.1)) {
                animatePlans = true
            }
        }
    }
}

struct PlanCard: View {
    let plan: SubscriptionPlan
    let isSelected: Bool
    let isPurchased: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(plan.title)
                        .font(.headline)
                    if isPurchased {
                        Text("Active")
                            .font(.caption2.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.green, in: Capsule())
                    }
                }
                Text(plan.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(plan.priceFormatted)
                .font(.title3.bold())
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(isSelected ? Color.blue.opacity(0.1) : Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
        )
        .scaleEffect(isSelected ? 1.02 : 1.0)
    }
}
