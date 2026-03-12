import SwiftUI

struct AddAlarmView: View {
    @ObservedObject var viewModel: AlarmViewModel
    @Environment(\.dismiss) private var dismiss

    var editingAlarm: Alarm?

    @State private var selectedTime: Date
    @State private var label: String
    @State private var repeatDays: Set<Weekday>
    @State private var snoozeEnabled: Bool
    @State private var soundName: String

    private let sounds = ["レーダー", "アポス", "バルバドス", "ブレインウェーブ", "チャイム", "クラシック", "コスモス", "デジタル", "ドリームランド", "エレクトリック", "フラワー", "ハープ", "ホームムービー", "メカニカル", "ミュージカルジュエル", "ノート", "オリエント", "ペルハム", "ピアノのリフ", "ポッドキャスト", "プロセス", "シヴァジー"]

    init(viewModel: AlarmViewModel, editingAlarm: Alarm? = nil) {
        self.viewModel = viewModel
        self.editingAlarm = editingAlarm
        if let alarm = editingAlarm {
            var components = DateComponents()
            components.hour = alarm.hour
            components.minute = alarm.minute
            let date = Calendar.current.date(from: components) ?? Date()
            _selectedTime = State(initialValue: date)
            _label = State(initialValue: alarm.label)
            _repeatDays = State(initialValue: Set(alarm.repeatDays))
            _snoozeEnabled = State(initialValue: alarm.snoozeEnabled)
            _soundName = State(initialValue: alarm.soundName)
        } else {
            _selectedTime = State(initialValue: Date())
            _label = State(initialValue: "アラーム")
            _repeatDays = State(initialValue: [])
            _snoozeEnabled = State(initialValue: true)
            _soundName = State(initialValue: "レーダー")
        }
    }

    var body: some View {
        NavigationView {
            Form {
                // Time picker
                Section {
                    DatePicker(
                        "",
                        selection: $selectedTime,
                        displayedComponents: .hourAndMinute
                    )
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(maxWidth: .infinity, alignment: .center)
                }

                // Repeat days
                Section(header: Text("繰り返し")) {
                    ForEach(Weekday.allCases) { day in
                        Button {
                            if repeatDays.contains(day) {
                                repeatDays.remove(day)
                            } else {
                                repeatDays.insert(day)
                            }
                        } label: {
                            HStack {
                                Text(day.fullName)
                                    .foregroundColor(.primary)
                                Spacer()
                                if repeatDays.contains(day) {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.accentColor)
                                }
                            }
                        }
                    }
                }

                // Label
                Section(header: Text("ラベル")) {
                    TextField("アラーム", text: $label)
                }

                // Sound
                Section(header: Text("サウンド")) {
                    NavigationLink {
                        SoundPickerView(soundName: $soundName, sounds: sounds)
                    } label: {
                        HStack {
                            Text("サウンド")
                            Spacer()
                            Text(soundName)
                                .foregroundColor(.secondary)
                        }
                    }
                }

                // Snooze
                Section {
                    Toggle("スヌーズ", isOn: $snoozeEnabled)
                }

                // Delete (edit mode only)
                if editingAlarm != nil {
                    Section {
                        Button(role: .destructive) {
                            if let alarm = editingAlarm,
                               let index = viewModel.alarms.firstIndex(where: { $0.id == alarm.id }) {
                                viewModel.deleteAlarm(at: IndexSet([index]))
                            }
                            dismiss()
                        } label: {
                            HStack {
                                Spacer()
                                Text("アラームを削除")
                                Spacer()
                            }
                        }
                    }
                }
            }
            .navigationTitle(editingAlarm == nil ? "アラームを追加" : "アラームを編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        save()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func save() {
        let components = Calendar.current.dateComponents([.hour, .minute], from: selectedTime)
        let hour = components.hour ?? 0
        let minute = components.minute ?? 0

        if let existing = editingAlarm {
            var updated = existing
            updated.hour = hour
            updated.minute = minute
            updated.label = label
            updated.repeatDays = Array(repeatDays)
            updated.snoozeEnabled = snoozeEnabled
            updated.soundName = soundName
            viewModel.updateAlarm(updated)
        } else {
            let alarm = Alarm(
                hour: hour,
                minute: minute,
                label: label,
                repeatDays: Array(repeatDays),
                snoozeEnabled: snoozeEnabled,
                soundName: soundName
            )
            viewModel.addAlarm(alarm)
        }
    }
}

struct SoundPickerView: View {
    @Binding var soundName: String
    let sounds: [String]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List(sounds, id: \.self) { sound in
            Button {
                soundName = sound
                dismiss()
            } label: {
                HStack {
                    Text(sound)
                        .foregroundColor(.primary)
                    Spacer()
                    if sound == soundName {
                        Image(systemName: "checkmark")
                            .foregroundColor(.accentColor)
                    }
                }
            }
        }
        .navigationTitle("サウンド")
        .navigationBarTitleDisplayMode(.inline)
    }
}
