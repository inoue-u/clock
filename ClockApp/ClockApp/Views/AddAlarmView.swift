import SwiftUI

struct AddAlarmView: View {
    @Environment(\.dismiss) private var dismiss

    var existingAlarm: Alarm?
    var onSave: (Alarm) -> Void

    @State private var selectedHour: Int
    @State private var selectedMinute: Int
    @State private var label: String
    @State private var repeatDays: Set<Int>
    @State private var snoozeEnabled: Bool
    @State private var soundName: String

    private let dayNames = ["日", "月", "火", "水", "木", "金", "土"]
    private let sounds = ["デフォルト", "レーダー", "アリーナ", "バンブー", "シェイク"]

    init(alarm: Alarm? = nil, onSave: @escaping (Alarm) -> Void) {
        self.existingAlarm = alarm
        self.onSave = onSave
        _selectedHour = State(initialValue: alarm?.hour ?? 8)
        _selectedMinute = State(initialValue: alarm?.minute ?? 0)
        _label = State(initialValue: alarm?.label ?? "")
        _repeatDays = State(initialValue: alarm?.repeatDays ?? [])
        _snoozeEnabled = State(initialValue: alarm?.snoozeEnabled ?? true)
        _soundName = State(initialValue: alarm?.soundName ?? "デフォルト")
    }

    var body: some View {
        NavigationView {
            Form {
                // Time Picker
                Section {
                    HStack {
                        Spacer()
                        timePicker
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }

                // Repeat
                Section("繰り返し") {
                    HStack {
                        ForEach(0..<7) { day in
                            Spacer()
                            Button(action: { toggleDay(day) }) {
                                Text(dayNames[day])
                                    .font(.system(size: 15, weight: .semibold))
                                    .frame(width: 36, height: 36)
                                    .background(repeatDays.contains(day) ? Color.orange : Color.gray.opacity(0.3))
                                    .foregroundColor(.white)
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }

                // Label
                Section("ラベル") {
                    TextField("アラーム", text: $label)
                }

                // Sound
                Section("サウンド") {
                    Picker("サウンド", selection: $soundName) {
                        ForEach(sounds, id: \.self) { sound in
                            Text(sound).tag(sound)
                        }
                    }
                }

                // Snooze
                Section {
                    Toggle("スヌーズ", isOn: $snoozeEnabled)
                        .tint(.orange)
                }
            }
            .navigationTitle(existingAlarm == nil ? "アラームを追加" : "アラームを編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") { dismiss() }
                        .foregroundColor(.orange)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        var alarm = existingAlarm ?? Alarm(
                            hour: selectedHour,
                            minute: selectedMinute,
                            label: label,
                            isEnabled: true,
                            repeatDays: repeatDays,
                            snoozeEnabled: snoozeEnabled,
                            soundName: soundName
                        )
                        alarm.hour = selectedHour
                        alarm.minute = selectedMinute
                        alarm.label = label
                        alarm.repeatDays = repeatDays
                        alarm.snoozeEnabled = snoozeEnabled
                        alarm.soundName = soundName
                        alarm.isEnabled = true
                        onSave(alarm)
                        dismiss()
                    }
                    .foregroundColor(.orange)
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private var timePicker: some View {
        HStack(spacing: 0) {
            // Hour picker
            Picker("時", selection: $selectedHour) {
                ForEach(0..<24) { h in
                    Text(String(format: "%02d", h)).tag(h)
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 80)
            .clipped()

            Text(":")
                .font(.title)
                .fontWeight(.semibold)

            // Minute picker
            Picker("分", selection: $selectedMinute) {
                ForEach(0..<60) { m in
                    Text(String(format: "%02d", m)).tag(m)
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 80)
            .clipped()
        }
        .frame(height: 180)
    }

    private func toggleDay(_ day: Int) {
        if repeatDays.contains(day) {
            repeatDays.remove(day)
        } else {
            repeatDays.insert(day)
        }
    }
}

#Preview {
    AddAlarmView(onSave: { _ in })
        .preferredColorScheme(.dark)
}
