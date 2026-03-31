import SwiftUI

struct AddFoodView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var caloriesText: String
    @FocusState private var focusedField: Field?

    var editingEntry: FoodEntry?
    var onSave: (FoodEntry) -> Void

    private enum Field {
        case name, calories
    }

    init(entry: FoodEntry? = nil, onSave: @escaping (FoodEntry) -> Void) {
        self.editingEntry = entry
        self.onSave = onSave
        _name = State(initialValue: entry?.name ?? "")
        _caloriesText = State(initialValue: entry.map { "\($0.calories)" } ?? "")
    }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
            && (Int(caloriesText) ?? 0) > 0
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                ScrollView {
                    VStack(spacing: 20) {
                        Spacer()
                            .frame(height: geo.size.height * 0.05)

                        VStack(spacing: 14) {
                            TextField("Food name", text: $name)
                                .focused($focusedField, equals: .name)
                                .textFieldStyle(.roundedBorder)
                                .submitLabel(.next)
                                .onSubmit { focusedField = .calories }

                            TextField("Calories", text: $caloriesText)
                                .focused($focusedField, equals: .calories)
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.numberPad)
                        }
                        .padding(.horizontal)

                        Button {
                            guard let cal = Int(caloriesText) else { return }
                            var entry = editingEntry ?? FoodEntry(name: "", calories: 0)
                            entry.name = name.trimmingCharacters(in: .whitespaces)
                            entry.calories = cal
                            onSave(entry)
                            dismiss()
                        } label: {
                            Text("Save")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    isValid ? Color.blue : Color.gray,
                                    in: RoundedRectangle(cornerRadius: 14)
                                )
                        }
                        .disabled(!isValid)
                        .padding(.horizontal)
                        .animation(.easeInOut(duration: 0.2), value: isValid)

                        Spacer()
                    }
                    .frame(minHeight: geo.size.height)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .onTapGesture {
                focusedField = nil
            }
            .navigationTitle(editingEntry == nil ? "Add Food" : "Edit Food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
