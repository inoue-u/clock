import SwiftUI
import WidgetKit

class AlarmStore: ObservableObject {
    @Published var alarms: [Alarm] = [] {
        didSet {
            Alarm.saveAll(alarms)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    init() {
        alarms = Alarm.loadAll()
    }

    func toggle(_ alarm: Alarm) {
        if let idx = alarms.firstIndex(of: alarm) {
            alarms[idx].isEnabled.toggle()
        }
    }

    func delete(at offsets: IndexSet) {
        alarms.remove(atOffsets: offsets)
    }

    func add(_ alarm: Alarm) {
        alarms.append(alarm)
        alarms.sort { ($0.hour, $0.minute) < ($1.hour, $1.minute) }
    }

    func update(_ alarm: Alarm) {
        if let idx = alarms.firstIndex(where: { $0.id == alarm.id }) {
            alarms[idx] = alarm
            alarms.sort { ($0.hour, $0.minute) < ($1.hour, $1.minute) }
        }
    }
}

struct AlarmView: View {
    @StateObject private var store = AlarmStore()
    @State private var showingAdd = false
    @State private var editingAlarm: Alarm? = nil

    var body: some View {
        NavigationView {
            List {
                ForEach(store.alarms) { alarm in
                    AlarmRow(alarm: alarm,
                             onToggle: { store.toggle(alarm) },
                             onEdit: { editingAlarm = alarm })
                }
                .onDelete(perform: store.delete)
            }
            .listStyle(.plain)
            .navigationTitle("アラーム")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                        .foregroundColor(.orange)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAdd = true }) {
                        Image(systemName: "plus")
                            .foregroundColor(.orange)
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddAlarmView(onSave: { store.add($0) })
            }
            .sheet(item: $editingAlarm) { alarm in
                AddAlarmView(alarm: alarm, onSave: { store.update($0) })
            }
            .overlay {
                if store.alarms.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "alarm")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("アラームがありません")
                            .foregroundColor(.gray)
                        Text("右上の + をタップして追加")
                            .font(.caption)
                            .foregroundColor(.gray.opacity(0.7))
                    }
                }
            }
        }
    }
}

struct AlarmRow: View {
    let alarm: Alarm
    let onToggle: () -> Void
    let onEdit: () -> Void

    var body: some View {
        Button(action: onEdit) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    if !alarm.label.isEmpty {
                        Text(alarm.label)
                            .font(.subheadline)
                            .foregroundColor(alarm.isEnabled ? .white : .gray)
                    }
                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        Text(timeMain(alarm))
                            .font(.system(size: 48, weight: .thin))
                            .foregroundColor(alarm.isEnabled ? .white : .gray)
                        Text(amPm(alarm))
                            .font(.title3)
                            .foregroundColor(alarm.isEnabled ? .white : .gray)
                    }
                    Text(alarm.repeatLabel)
                        .font(.caption)
                        .foregroundColor(alarm.isEnabled ? .orange : .gray)
                }
                Spacer()
                Toggle("", isOn: Binding(
                    get: { alarm.isEnabled },
                    set: { _ in onToggle() }
                ))
                .labelsHidden()
                .tint(.orange)
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }

    private func timeMain(_ alarm: Alarm) -> String {
        let h = alarm.hour % 12 == 0 ? 12 : alarm.hour % 12
        return String(format: "%d:%02d", h, alarm.minute)
    }

    private func amPm(_ alarm: Alarm) -> String {
        alarm.hour < 12 ? "AM" : "PM"
    }
}

#Preview {
    AlarmView()
        .preferredColorScheme(.dark)
}
