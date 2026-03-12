import SwiftUI

struct StopwatchView: View {
    @StateObject private var viewModel = StopwatchViewModel()

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Time display
                Spacer()
                Text(StopwatchViewModel.format(viewModel.displayTime))
                    .font(.system(size: 82, weight: .thin, design: .monospaced))
                    .monospacedDigit()
                    .minimumScaleFactor(0.5)
                    .padding(.horizontal)
                Spacer()

                // Buttons
                HStack(spacing: 0) {
                    Spacer()
                    // Lap / Reset button
                    CircleButton(
                        title: viewModel.isRunning ? "ラップ" : "リセット",
                        foreground: .primary,
                        background: Color(.systemGray5),
                        enabled: viewModel.isRunning || viewModel.displayTime > 0
                    ) {
                        viewModel.lap()
                    }
                    Spacer()
                    Spacer()
                    // Start / Stop button
                    CircleButton(
                        title: viewModel.isRunning ? "ストップ" : "スタート",
                        foreground: viewModel.isRunning ? Color.red : Color.green,
                        background: viewModel.isRunning ? Color.red.opacity(0.2) : Color.green.opacity(0.2)
                    ) {
                        if viewModel.isRunning {
                            viewModel.stop()
                        } else {
                            viewModel.start()
                        }
                    }
                    Spacer()
                }
                .padding(.bottom, 16)

                // Lap list
                Divider()
                List {
                    ForEach(Array(viewModel.laps.enumerated()), id: \.element.id) { index, lap in
                        HStack {
                            Text("ラップ \(lap.id)")
                                .foregroundColor(lapColor(index: viewModel.laps.count - 1 - index))
                            Spacer()
                            Text(StopwatchViewModel.format(lap.lapTime))
                                .monospacedDigit()
                                .foregroundColor(lapColor(index: viewModel.laps.count - 1 - index))
                        }
                        .font(.system(.body, design: .monospaced))
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("ストップウォッチ")
        }
    }

    private func lapColor(index: Int) -> Color {
        if let fastest = viewModel.fastestLapIndex, index == fastest { return .green }
        if let slowest = viewModel.slowestLapIndex, index == slowest { return .red }
        return .primary
    }
}

struct CircleButton: View {
    let title: String
    let foreground: Color
    let background: Color
    var enabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(enabled ? foreground : foreground.opacity(0.4))
                .frame(width: 80, height: 80)
                .background(enabled ? background : background.opacity(0.4))
                .clipShape(Circle())
        }
        .disabled(!enabled)
    }
}
