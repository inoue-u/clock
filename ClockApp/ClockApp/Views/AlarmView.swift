import SwiftUI

struct AlarmView: View {
    @ObservedObject var viewModel: AlarmViewModel
    @State private var showAddAlarm = false
    @State private var editingAlarm: Alarm?

    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.alarms.sorted(by: {
                    let lhsMinutes = $0.hour * 60 + $0.minute
                    let rhsMinutes = $1.hour * 60 + $1.minute
                    return lhsMinutes < rhsMinutes
                })) { alarm in
                    AlarmRow(alarm: alarm) {
                        viewModel.toggleAlarm(alarm)
                    } onTap: {
                        editingAlarm = alarm
                    }
                }
                .onDelete { offsets in
                    let sorted = viewModel.alarms.sorted(by: {
                        let lhsMinutes = $0.hour * 60 + $0.minute
                        let rhsMinutes = $1.hour * 60 + $1.minute
                        return lhsMinutes < rhsMinutes
                    })
                    let idsToDelete = offsets.map { sorted[$0].id }
                    let originalOffsets = IndexSet(
                        idsToDelete.compactMap { id in
                            viewModel.alarms.firstIndex(where: { $0.id == id })
                        }
                    )
                    viewModel.deleteAlarm(at: originalOffsets)
                }
            }
            .listStyle(.plain)
            .navigationTitle("アラーム")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddAlarm = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddAlarm) {
                AddAlarmView(viewModel: viewModel)
            }
            .sheet(item: $editingAlarm) { alarm in
                AddAlarmView(viewModel: viewModel, editingAlarm: alarm)
            }
        }
    }
}

struct AlarmRow: View {
    let alarm: Alarm
    let onToggle: () -> Void
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(alarm.timeString)
                        .font(.system(size: 52, weight: .thin))
                        .foregroundColor(alarm.isEnabled ? .primary : .secondary)
                        .monospacedDigit()
                    HStack(spacing: 4) {
                        Text(alarm.label)
                            .font(.subheadline)
                            .foregroundColor(alarm.isEnabled ? .primary : .secondary)
                        Text("・")
                            .foregroundColor(.secondary)
                        Text(alarm.repeatDescription)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                Spacer()
                Toggle("", isOn: Binding(
                    get: { alarm.isEnabled },
                    set: { _ in onToggle() }
                ))
                .labelsHidden()
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}
