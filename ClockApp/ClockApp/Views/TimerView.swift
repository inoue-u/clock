import SwiftUI

struct TimerView: View {
    @StateObject private var viewModel = TimerViewModel()

    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                Spacer()

                switch viewModel.state {
                case .idle, .finished:
                    // Picker wheel
                    HStack(spacing: 0) {
                        Spacer()
                        PickerColumn(range: 0..<24, selection: $viewModel.selectedHours, unit: "時間")
                        PickerColumn(range: 0..<60, selection: $viewModel.selectedMinutes, unit: "分")
                        PickerColumn(range: 0..<60, selection: $viewModel.selectedSeconds, unit: "秒")
                        Spacer()
                    }

                case .running, .paused:
                    // Countdown
                    ZStack {
                        Circle()
                            .stroke(Color(.systemGray5), lineWidth: 4)
                            .frame(width: 260, height: 260)
                        Circle()
                            .trim(from: 0, to: CGFloat(viewModel.remainingTime / viewModel.totalSelectedTime))
                            .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                            .frame(width: 260, height: 260)
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 0.1), value: viewModel.remainingTime)
                        Text(TimerViewModel.format(viewModel.remainingTime))
                            .font(.system(size: 70, weight: .thin, design: .monospaced))
                            .monospacedDigit()
                    }
                }

                Spacer()

                // Buttons
                HStack(spacing: 0) {
                    Spacer()

                    switch viewModel.state {
                    case .idle:
                        CircleButton(
                            title: "キャンセル",
                            foreground: .primary,
                            background: Color(.systemGray5),
                            enabled: false,
                            action: {}
                        )
                        Spacer()
                        Spacer()
                        CircleButton(
                            title: "開始",
                            foreground: .green,
                            background: Color.green.opacity(0.2),
                            enabled: viewModel.totalSelectedTime > 0
                        ) {
                            viewModel.start()
                        }

                    case .running:
                        CircleButton(
                            title: "キャンセル",
                            foreground: .primary,
                            background: Color(.systemGray5)
                        ) {
                            viewModel.cancel()
                        }
                        Spacer()
                        Spacer()
                        CircleButton(
                            title: "一時停止",
                            foreground: .yellow,
                            background: Color.yellow.opacity(0.2)
                        ) {
                            viewModel.pause()
                        }

                    case .paused:
                        CircleButton(
                            title: "キャンセル",
                            foreground: .primary,
                            background: Color(.systemGray5)
                        ) {
                            viewModel.cancel()
                        }
                        Spacer()
                        Spacer()
                        CircleButton(
                            title: "再開",
                            foreground: .green,
                            background: Color.green.opacity(0.2)
                        ) {
                            viewModel.resume()
                        }

                    case .finished:
                        CircleButton(
                            title: "キャンセル",
                            foreground: .primary,
                            background: Color(.systemGray5)
                        ) {
                            viewModel.cancel()
                        }
                        Spacer()
                        Spacer()
                        CircleButton(
                            title: "開始",
                            foreground: .green,
                            background: Color.green.opacity(0.2),
                            enabled: viewModel.totalSelectedTime > 0
                        ) {
                            viewModel.cancel()
                            viewModel.start()
                        }
                    }

                    Spacer()
                }

                Spacer()
            }
            .navigationTitle("タイマー")
        }
    }
}

struct PickerColumn: View {
    let range: Range<Int>
    @Binding var selection: Int
    let unit: String

    var body: some View {
        HStack(spacing: 2) {
            Picker("", selection: $selection) {
                ForEach(range, id: \.self) { value in
                    Text("\(value)").tag(value)
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 60)
            .clipped()

            Text(unit)
                .font(.subheadline)
                .frame(width: 36, alignment: .leading)
        }
    }
}
