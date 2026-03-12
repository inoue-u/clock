import SwiftUI

struct WorldClockView: View {
    @ObservedObject var viewModel: WorldClockViewModel
    @State private var isEditing = false
    @State private var showAddSheet = false

    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.clocks) { clock in
                    WorldClockRow(clock: clock, currentTime: viewModel.currentTime)
                }
                .onDelete { offsets in
                    viewModel.deleteClock(at: offsets)
                }
                .onMove { source, dest in
                    viewModel.moveClock(from: source, to: dest)
                }
            }
            .listStyle(.plain)
            .navigationTitle("世界時計")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddWorldClockView(viewModel: viewModel)
            }
        }
    }
}

struct WorldClockRow: View {
    let clock: WorldClock
    let currentTime: Date

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(clock.dayDescription(from: currentTime))
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(clock.cityName)
                    .font(.title2)
                    .fontWeight(.light)
                Text(clock.utcOffsetString())
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text(clock.currentTime(from: currentTime))
                .font(.system(size: 52, weight: .thin, design: .default))
                .monospacedDigit()
        }
        .padding(.vertical, 8)
    }
}

struct AddWorldClockView: View {
    @ObservedObject var viewModel: WorldClockViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    var filtered: [WorldClock] {
        if searchText.isEmpty {
            return WorldClock.presets
        }
        return WorldClock.presets.filter {
            $0.cityName.localizedCaseInsensitiveContains(searchText) ||
            $0.timeZoneIdentifier.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationView {
            List(filtered) { preset in
                Button {
                    viewModel.addClock(preset)
                    dismiss()
                } label: {
                    VStack(alignment: .leading) {
                        Text(preset.cityName)
                            .foregroundColor(.primary)
                        Text(preset.utcOffsetString())
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .searchable(text: $searchText, prompt: "都市を検索")
            .navigationTitle("都市を選択")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") { dismiss() }
                }
            }
        }
    }
}
