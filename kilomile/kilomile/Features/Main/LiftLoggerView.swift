import SwiftUI

/// 11 · Lift logger
struct LiftLoggerView: View {
    @Environment(TrainingStore.self) private var store
    let onFinish: (WorkoutSummary) -> Void

    @State private var exercises: [LiftExercise] = []
    @State private var restRemaining = 75
    @State private var restIsRunning = false
    @State private var startedAt = Date.now

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Lower body").kmText(.display)
                Text("STRENGTH  ·  45 MIN").kmText(.label, color: .kmLime).padding(.top, 14)

                VStack(spacing: 16) {
                    ForEach($exercises.indices, id: \.self) { index in
                        exerciseCard(index: index)
                    }
                }
                .padding(.top, 28)

                restTimerCard.padding(.top, 18)

                Button("Finish workout") { onFinish(summary) }
                    .buttonStyle(.kmPrimary)
                    .padding(.top, 40)
            }
            .padding(.horizontal, KM.screenPadding)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color.kmBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .onAppear { if exercises.isEmpty { exercises = store.makeLowerBodyWorkout() } }
        .task(id: restIsRunning) {
            guard restIsRunning else { return }
            while restRemaining > 0, !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                restRemaining -= 1
            }
            restIsRunning = false
        }
    }

    private var summary: WorkoutSummary {
        var volume = 0.0
        for exercise in exercises {
            for set in exercise.sets where set.isDone {
                let weight = Double(set.weight.replacingOccurrences(of: ",", with: ".")) ?? 0
                let reps = Double(set.reps) ?? 0
                volume += weight * reps
            }
        }
        return WorkoutSummary(
            title: "Lower body strength",
            durationSeconds: max(0, Int(Date.now.timeIntervalSince(startedAt))),
            volumeKg: Int(volume.rounded())
        )
    }

    // MARK: Exercise card

    private func exerciseCard(index: Int) -> some View {
        let exercise = exercises[index]
        return VStack(alignment: .leading, spacing: 0) {
            Text("\(String(format: "%02d", index + 1))  \(exercise.name.uppercased())").kmText(.bodyStrong)
            Text("\(exercise.targetSets) sets  ·  \(exercise.targetReps) reps")
                .kmText(.caption, color: .kmTextSecondary)
                .padding(.top, 8)

            Grid(horizontalSpacing: 12, verticalSpacing: 12) {
                GridRow {
                    columnHeader("SET", alignment: .leading)
                    columnHeader("KG")
                    columnHeader("REPS")
                    columnHeader("DONE", alignment: .trailing)
                }
                .padding(.top, 24)

                Rectangle().fill(Color.kmStroke).frame(height: 1)
                    .gridCellColumns(4)

                ForEach($exercises[index].sets) { $set in
                    let number = (exercises[index].sets.firstIndex { $0.id == set.id } ?? 0) + 1
                    GridRow {
                        Text("\(number)").kmText(.bodyStrong, color: .kmTextSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        entryField($set.weight)
                        entryField($set.reps)
                        Button {
                            set.isDone.toggle()
                            if set.isDone {
                                restRemaining = 75
                                restIsRunning = true
                            }
                        } label: {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(set.isDone ? Color.kmOnLime : Color.clear)
                                .frame(width: 24, height: 24)
                                .background(set.isDone ? Color.kmLime : Color.kmSurfaceRaised, in: .rect(cornerRadius: 8))
                                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(set.isDone ? Color.clear : Color.kmStroke))
                        }
                        .buttonStyle(.plain)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .accessibilityLabel("Set \(number) done")
                        .accessibilityAddTraits(set.isDone ? .isSelected : [])
                    }
                }
            }

            Button {
                exercises[index].sets.append(LiftSet())
            } label: {
                Text("+ Add set")
            }
            .kmText(.label, color: .kmLime)
            .padding(.top, 20)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
        .shadow(color: .black.opacity(0.22), radius: 8, y: 4)
    }

    private func columnHeader(_ text: String, alignment: Alignment = .center) -> some View {
        Text(text).kmText(.label, color: .kmTextTertiary)
            .frame(maxWidth: .infinity, alignment: alignment)
    }

    private func entryField(_ text: Binding<String>) -> some View {
        TextField("—", text: text, prompt: Text("—").foregroundStyle(Color.kmText))
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.center)
            .kmText(.bodyStrong)
            .frame(width: 60, height: 36)
            .background(Color.kmSurfaceRaised, in: .rect(cornerRadius: 8))
    }

    // MARK: Rest timer

    private var restTimerCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                KMSectionLabel("Rest timer")
                Text(Format.clock(restRemaining))
                    .kmText(.heading)
                    .fontDesign(.monospaced)
                    .monospacedDigit()
            }
            Spacer()
            HStack(spacing: 20) {
                Button("− 15s") { restRemaining = max(0, restRemaining - 15) }
                Button("+ 15s") { restRemaining += 15 }
            }
            .kmText(.label)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.kmSurfaceRaised, in: .rect(cornerRadius: KM.cardRadius))
    }
}

#Preview("Lift logger") {
    NavigationStack { LiftLoggerView(onFinish: { _ in }) }.previewEnvironment()
}
