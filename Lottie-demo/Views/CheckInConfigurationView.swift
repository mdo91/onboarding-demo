//
//  CheckInConfigurationView.swift
//  Lottie-demo
//

import SwiftUI

struct CheckInRow: View {
    let leading: Image
    let title: String
    let value: String
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            HStack {
                leading
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                Text(title)
                    .font(.headline)
                Spacer()
                Text(value)
                    .foregroundColor(.primary)
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, 14)
    }
}

struct CheckInConfigurationView: View {
    // Repeat configuration
    @State private var repeatEnabled: Bool = true
    @State private var selectedDays: Set<Int> = [4] // 0=Sun ... 6=Sat (Thu selected)
    @State private var showRepeatSheet: Bool = false
    @State private var repeatText: String = "Every day"
    @State private var selectedTime: Date = {
        var comps = DateComponents()
        comps.hour = 9; comps.minute = 0
        return Calendar.current.date(from: comps) ?? Date()
    }()
    @State private var showTimeSheet: Bool = false

    private var timeText: String {
        let f = DateFormatter()
        f.timeStyle = .short
        return f.string(from: selectedTime)
    }

    var body: some View {
        VStack(spacing: 16) {
            // Mascot image
            Image("zofo-list")
                .resizable()
                .scaledToFit()
                .frame(width: 160, height: 160)
                .accessibilityHidden(true)

            VStack(spacing: 0) {
                CheckInRow(leading: Image("repeat-icon"), title: "Repeat", value: repeatText) {
                    // Map summary to sheet state: "Every day" means disabled in sheet
                    repeatEnabled = (repeatText != "Every day")
                    showRepeatSheet = true
                }
                Divider()
                CheckInRow(leading: Image("calendar-icon"), title: "Time", value: timeText) {
                    showTimeSheet = true
                }
            }
            .padding(16)
            .background(Color.purple.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .sheet(isPresented: $showTimeSheet) {
                TimePickerSheet(date: $selectedTime)
            }
            .sheet(isPresented: $showRepeatSheet) {
                RepeatPickerSheet(
                    enabled: $repeatEnabled,
                    selectedDays: $selectedDays,
                    summaryText: Binding(
                        get: { repeatText },
                        set: { repeatText = $0 }
                    )
                )
            }
        }
    }
}

struct TimePickerSheet: View {
    @Binding var date: Date
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Time")
                    .font(.headline)
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.top, 20)

            DatePicker("", selection: $date, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(maxWidth: .infinity)
                .padding(.horizontal)

            Spacer(minLength: 0)
        }
        .presentationDetents([.fraction(0.35)])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Repeat Picker Sheet

private let daySymbols: [String] = ["S","M","T","W","T","F","S"]

struct RepeatPickerSheet: View {
    @Binding var enabled: Bool
    @Binding var selectedDays: Set<Int> // 0..6
    @Binding var summaryText: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Button(action: { dismiss() }) {
                    Image("back-icon")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundColor(.primary)
                }
                Spacer()
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.secondary.opacity(0.4))
                    .frame(width: 40, height: 3)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)

            Text(enabled ? titleText : "Repeat is off")
                .font(.system(size: 24, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)

            // Toggle
            HStack(spacing: 12) {
                Image("repeat-icon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Repeat").font(.headline)
                    Text("reminder on selected days")
                        .foregroundColor(enabled ? .secondary : .secondary.opacity(0.6))
                        .font(.subheadline)
                }
                Spacer()
                Toggle("", isOn: $enabled).labelsHidden()
            }
            .padding(.horizontal, 16)

            if enabled {
                // Days row
            HStack(alignment: .center, spacing: 12) {
                    Image("calendar-icon")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                    Text("Days").font(.headline)
                    Spacer()
                }
            .padding(.horizontal, 16)

                HStack(spacing: 12) {
                    ForEach(0..<7) { idx in
                        DayCircle(symbol: daySymbols[idx], selected: selectedDays.contains(idx)) {
                            toggleDay(idx)
                        }
                    }
                }
            .padding(.horizontal, 16)
            }

            Spacer(minLength: 0)
        }
        .presentationDetents([.large])
        .onChange(of: selectedDays) { _ in
            if enabled {
                summaryText = summary(for: selectedDays)
            }
        }
        .onChange(of: enabled) { isOn in
            if !isOn {
                summaryText = "Every day"
            } else {
                // If enabling and current summary is "Every day", switch to Weekdays by default
                if summaryText == "Every day" && selectedDays.isEmpty {
                    selectedDays = [1,2,3,4,5]
                }
                summaryText = summary(for: selectedDays)
            }
        }
        .onAppear {
            if enabled {
                summaryText = summary(for: selectedDays)
            } else {
                summaryText = "Every day"
            }
        }
    }

    private var titleText: String {
        if !enabled { return "Repeat is off" }
        if selectedDays.count == 1, let day = selectedDays.first {
            return "Repeats every week on \(weekdayName(day))"
        }
        if selectedDays.count == 7 { return "Repeats every day" }
        if selectedDays.isEmpty { return "Custom repeat" }
        return "Custom repeat"
    }

    private func weekdayName(_ idx: Int) -> String {
        let names = Calendar.current.weekdaySymbols // Sunday first
        return names[idx]
    }

    private func toggleDay(_ idx: Int) {
        if selectedDays.contains(idx) {
            selectedDays.remove(idx)
        } else {
            selectedDays.insert(idx)
        }
    }

    private func summary(for set: Set<Int>) -> String {
        if set.count == 7 { return "Every day" }
        if set.isEmpty { return "Off" }
        if set == [1,2,3,4,5] { return "Weekdays" }
        let short = ["Sun","Mon","Tue","Wed","Thu","Fri","Sat"]
        let sorted = set.sorted()
        return sorted.map { short[$0] }.joined(separator: ", ")
    }
}

struct DayCircle: View {
    let symbol: String
    let selected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(symbol)
                .font(.subheadline.weight(.semibold))
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(selected ? Color.purple.opacity(0.2) : Color(.systemGray5))
                )
                .overlay(
                    Circle().stroke(selected ? Color.purple : Color.clear, lineWidth: selected ? 1 : 0)
                )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    CheckInConfigurationView()
        .padding()
}


