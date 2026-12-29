import SwiftUI

/// 06 · Body stats
struct BodyStatsView: View {
    @Environment(AppModel.self) private var model
    let onContinue: () -> Void

    @State private var showsDatePicker = false

    var body: some View {
        @Bindable var model = model

        OnboardingScaffold(
            step: 4,
            title: "A little about you",
            subtitle: "These details help personalize your plan.",
            canContinue: isValid,
            onContinue: onContinue
        ) {
            VStack(alignment: .leading, spacing: 24) {
                field("Height") {
                    HStack {
                        TextField("0", text: $model.heightText)
                            .keyboardType(.numberPad)
                            .kmText(.heading)
                        Menu {
                            Picker("Height unit", selection: heightUnitBinding) {
                                ForEach(HeightUnit.allCases) { Text($0.label).tag($0) }
                            }
                        } label: {
                            unitLabel(model.heightUnit.label)
                        }
                    }
                }

                field("Weight") {
                    HStack {
                        TextField("0", text: $model.weightText)
                            .keyboardType(.numberPad)
                            .kmText(.heading)
                        Menu {
                            Picker("Weight unit", selection: weightUnitBinding) {
                                ForEach(WeightUnit.allCases) { Text($0.label).tag($0) }
                            }
                        } label: {
                            unitLabel(model.weightUnit.label)
                        }
                    }
                }

                field("Date of birth") {
                    Button {
                        showsDatePicker = true
                    } label: {
                        Text(model.birthDate.map { $0.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year()) }
                             ?? "DD  /  MM  /  YYYY")
                            .kmText(.body, color: model.birthDate == nil ? .kmTextTertiary : .kmText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                }

                Text("Your information stays private.").kmText(.caption, color: .kmTextTertiary)
            }
        }
        .sheet(isPresented: $showsDatePicker) {
            BirthDateSheet(date: $model.birthDate)
                .presentationDetents([.medium])
        }
    }

    private var isValid: Bool {
        Double(model.heightText) != nil && Double(model.weightText) != nil && model.birthDate != nil
    }

    private var heightUnitBinding: Binding<HeightUnit> {
        Binding(get: { model.heightUnit }, set: { model.convertHeight(to: $0) })
    }

    private var weightUnitBinding: Binding<WeightUnit> {
        Binding(get: { model.weightUnit }, set: { model.convertWeight(to: $0) })
    }

    private func unitLabel(_ text: String) -> some View {
        HStack(spacing: 6) {
            Text(text)
            Image(systemName: "chevron.down").font(.system(size: 8, weight: .bold))
        }
        .kmText(.body, color: .kmTextSecondary)
    }

    private func field<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            KMSectionLabel(label)
            content()
                .padding(.horizontal, 18)
                .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                .background(Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
        }
    }
}

private struct BirthDateSheet: View {
    @Binding var date: Date?
    @Environment(\.dismiss) private var dismiss
    @State private var draft = Calendar.current.date(byAdding: .year, value: -30, to: .now) ?? .now

    var body: some View {
        NavigationStack {
            DatePicker("Date of birth", selection: $draft, in: ...Date.now, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .padding()
                .navigationTitle("Date of birth")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel", systemImage: "xmark") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", systemImage: "checkmark") {
                            date = draft
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
        }
        .onAppear { if let date { draft = date } }
    }
}

#Preview("Body stats") {
    NavigationStack { BodyStatsView(onContinue: {}) }.previewEnvironment()
}
