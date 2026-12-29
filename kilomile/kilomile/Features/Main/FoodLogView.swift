import SwiftUI

/// 13 · Food log
struct FoodLogView: View {
    @Environment(AppModel.self) private var model
    @Environment(TrainingStore.self) private var store
    @State private var search = ""
    @State private var addSheet: AddFoodRequest?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TabHeader(
                        caption: Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()),
                        title: "Food log"
                    )
                    summary.padding(.top, 20)
                    searchField.padding(.top, 24)

                    HStack {
                        KMSectionLabel("Meals")
                        Spacer()
                        Button("+ Quick add") { addSheet = AddFoodRequest(meal: .snacks) }
                            .kmText(.label, color: .kmLime)
                    }
                    .padding(.top, 30)

                    VStack(spacing: 12) {
                        ForEach([Meal.breakfast, .lunch, .dinner]) { mealCard($0) }
                    }
                    .padding(.top, 14)

                    snacksRow.padding(.top, 24)
                }
                .padding(.horizontal, KM.screenPadding)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.kmBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $addSheet) { request in
                AddFoodSheet(request: request)
                    .presentationDetents([.large])
            }
        }
    }

    // MARK: Summary

    private var summary: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(model.hideCalories ? "•••" : Format.number(store.eatenKcal))
                    .kmText(.number).monospacedDigit()
                Text(model.hideCalories ? "kcal" : "/ \(Format.number(store.targets.kcal)) kcal")
                    .kmText(.body, color: .kmTextSecondary)
            }
            KMProgressBar(value: model.hideCalories ? 0 : store.kcalProgress, height: 6)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Search

    private var searchField: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass").foregroundStyle(Color.kmTextSecondary)
            TextField("Search foods", text: $search, prompt: Text("Search foods").foregroundStyle(Color.kmTextSecondary))
                .kmText(.body)
                .submitLabel(.search)
                .onSubmit {
                    let name = search.trimmingCharacters(in: .whitespaces)
                    guard !name.isEmpty else { return }
                    addSheet = AddFoodRequest(meal: .snacks, name: name)
                    search = ""
                }
            Button {
                // TODO: barcode scanning (VisionKit DataScannerViewController).
            } label: {
                Image(systemName: "barcode.viewfinder").foregroundStyle(Color.kmTextSecondary)
            }
            .accessibilityLabel("Scan barcode")
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, minHeight: 52)
        .background(Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
    }

    // MARK: Meals

    private func mealCard(_ meal: Meal) -> some View {
        let entries = store.entries(for: meal)
        return Button {
            addSheet = AddFoodRequest(meal: meal)
        } label: {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 14) {
                    Text(meal.title).kmText(.bodyStrong)
                    Text(entries.isEmpty ? "Nothing logged yet" : entries.map(\.name).joined(separator: ", "))
                        .kmText(.caption, color: .kmTextSecondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 8)
                if entries.isEmpty {
                    Label("Add food", systemImage: "plus").labelStyle(TrailingIconLabelStyle())
                        .kmText(.label, color: .kmLime)
                } else {
                    Text(model.hideCalories ? "•••" : "\(store.kcal(for: meal)) kcal").kmText(.label)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, minHeight: 80, alignment: .topLeading)
            .background(Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
        }
        .buttonStyle(.plain)
    }

    private var snacksRow: some View {
        Button {
            addSheet = AddFoodRequest(meal: .snacks)
        } label: {
            HStack {
                KMSectionLabel("Snacks")
                Spacer()
                if store.entries(for: .snacks).isEmpty {
                    Label("Add food", systemImage: "plus").labelStyle(TrailingIconLabelStyle())
                        .kmText(.label, color: .kmLime)
                } else {
                    Text(model.hideCalories ? "•••" : "\(store.kcal(for: .snacks)) kcal").kmText(.label)
                }
            }
            .padding(.horizontal, 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Add food

struct AddFoodRequest: Identifiable {
    let id = UUID()
    var meal: Meal
    var name = ""
}

private struct AddFoodSheet: View {
    @Environment(TrainingStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let request: AddFoodRequest
    @State private var name = ""
    @State private var meal: Meal = .snacks
    @State private var kcal = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var fat = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Food", text: $name)
                    Picker("Meal", selection: $meal) {
                        ForEach(Meal.allCases) { Text($0.title).tag($0) }
                    }
                }
                Section("Energy and macros") {
                    numberRow("Calories (kcal)", text: $kcal)
                    numberRow("Protein (g)", text: $protein)
                    numberRow("Carbs (g)", text: $carbs)
                    numberRow("Fat (g)", text: $fat)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.kmBackground)
            .navigationTitle("Add food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", systemImage: "checkmark", action: save)
                        .buttonStyle(.borderedProminent)
                        .disabled(!isValid)
                }
            }
        }
        .onAppear {
            name = request.name
            meal = request.meal
        }
    }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && (Int(kcal) ?? 0) > 0
    }

    private func numberRow(_ title: String, text: Binding<String>) -> some View {
        LabeledContent(title) {
            TextField("0", text: text)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
        }
    }

    private func save() {
        store.add(FoodEntry(
            name: name.trimmingCharacters(in: .whitespaces),
            meal: meal,
            kcal: Int(kcal) ?? 0,
            protein: Int(protein) ?? 0,
            carbs: Int(carbs) ?? 0,
            fat: Int(fat) ?? 0
        ))
        dismiss()
    }
}

#Preview("Food log") {
    FoodLogView().previewEnvironment()
}

#Preview("Add food") {
    AddFoodSheet(request: AddFoodRequest(meal: .dinner)).previewEnvironment()
}
