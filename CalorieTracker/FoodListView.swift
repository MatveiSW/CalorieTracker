import SwiftUI

struct FoodListView: View {
    @State private var entries: [FoodEntry] = FoodStorage.load()
    @State private var showAddSheet = false
    @State private var editingEntry: FoodEntry?

    private var totalCalories: Int {
        entries.reduce(0) { $0 + $1.calories }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                totalHeader

                if entries.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(entries) { entry in
                            HStack {
                                Text(entry.name)
                                    .font(.body)
                                Spacer()
                                Text("\(entry.calories) kcal")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                editingEntry = entry
                            }
                        }
                        .onDelete { indexSet in
                            entries.remove(atOffsets: indexSet)
                            FoodStorage.save(entries)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Calorie Tracker")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddFoodView { entry in
                    entries.append(entry)
                    FoodStorage.save(entries)
                }
            }
            .sheet(item: $editingEntry) { entry in
                AddFoodView(entry: entry) { updated in
                    if let index = entries.firstIndex(where: { $0.id == updated.id }) {
                        entries[index] = updated
                        FoodStorage.save(entries)
                    }
                }
            }
        }
    }

    private var totalHeader: some View {
        VStack(spacing: 4) {
            Text("\(totalCalories)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .animation(.easeInOut, value: totalCalories)
            Text("kcal today")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color(.secondarySystemBackground))
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "fork.knife")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text("No entries yet")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("Tap + to add food")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
            Spacer()
        }
    }
}
