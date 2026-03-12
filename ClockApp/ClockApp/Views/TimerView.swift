import SwiftUI
import AudioToolbox

struct TimerView: View {
    @State private var selectedHours = 0
    @State private var selectedMinutes = 0
    @State private var selectedSeconds = 0
    @State private var remaining: TimeInterval = 0
    @State private var isRunning = false
    @State private var isPaused = false
    @State private var timer: Timer? = nil
    @State private var endDate: Date? = nil
    @State private var accumulatedRemaining: TimeInterval = 0
    @State private var isFinished = false

    private var totalSeconds: TimeInterval {
        TimeInterval(selectedHours * 3600 + selectedMinutes * 60 + selectedSeconds)
    }

    private var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        let r = isRunning ? remaining : (isPaused ? accumulatedRemaining : totalSeconds)
        return 1.0 - (r / totalSeconds)
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if isRunning || isPaused {
                    // Running state: circular progress
                    ZStack {
                        Circle()
                            .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                            .frame(width: 280, height: 280)

                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(Color.orange, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .frame(width: 280, height: 280)
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 0.5), value: progress)

                        Text(formatRemaining())
                            .font(.system(size: 64, weight: .thin, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    .padding(.top, 40)
                } else {
                    // Setup state: pickers
                    HStack(spacing: 0) {
                        pickerColumn(range: 0..<24, selection: $selectedHours, label: "時間")
                        pickerColumn(range: 0..<60, selection: $selectedMinutes, label: "分")
                        pickerColumn(range: 0..<60, selection: $selectedSeconds, label: "秒")
                    }
                    .frame(height: 200)
                    .padding(.top, 40)
                }

                // Buttons
                HStack(spacing: 60) {
                    if isRunning || isPaused {
                        // Cancel button
                        Button(action: cancel) {
                            ZStack {
                                Circle()
                                    .fill(Color.gray.opacity(0.3))
                                    .frame(width: 80, height: 80)
                                Text("キャンセル")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                        }
                    } else {
                        // Placeholder (empty)
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 80, height: 80)
                    }

                    // Start/Pause button
                    Button(action: startPauseResume) {
                        ZStack {
                            Circle()
                                .fill(buttonColor.opacity(0.3))
                                .frame(width: 80, height: 80)
                            Text(buttonLabel)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(buttonColor)
                        }
                    }
                    .disabled(!isRunning && !isPaused && totalSeconds == 0)
                }
                .padding(.top, 40)

                Spacer()
            }
            .navigationTitle("タイマー")
            .navigationBarTitleDisplayMode(.large)
            .alert("タイマー終了", isPresented: $isFinished) {
                Button("OK") { cancel() }
            } message: {
                Text("タイマーが終了しました")
            }
        }
    }

    // MARK: - Subviews

    private func pickerColumn(range: Range<Int>, selection: Binding<Int>, label: String) -> some View {
        VStack {
            Picker(label, selection: selection) {
                ForEach(range) { v in
                    Text(String(format: "%02d", v)).tag(v)
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 100)
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }

    // MARK: - Button state

    private var buttonLabel: String {
        if isRunning { return "一時停止" }
        if isPaused { return "再開" }
        return "開始"
    }

    private var buttonColor: Color {
        if isRunning { return .orange }
        return .green
    }

    // MARK: - Actions

    private func startPauseResume() {
        if isRunning {
            // Pause
            timer?.invalidate()
            timer = nil
            if let end = endDate {
                accumulatedRemaining = max(0, end.timeIntervalSinceNow)
            }
            isRunning = false
            isPaused = true
        } else if isPaused {
            // Resume
            endDate = Date().addingTimeInterval(accumulatedRemaining)
            remaining = accumulatedRemaining
            startTimer()
            isPaused = false
            isRunning = true
        } else {
            // Start fresh
            remaining = totalSeconds
            accumulatedRemaining = totalSeconds
            endDate = Date().addingTimeInterval(totalSeconds)
            startTimer()
            isRunning = true
            isPaused = false
        }
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            guard let end = endDate else { return }
            remaining = max(0, end.timeIntervalSinceNow)
            if remaining <= 0 {
                timer?.invalidate()
                timer = nil
                isRunning = false
                isPaused = false
                isFinished = true
                AudioServicesPlaySystemSound(1005)
            }
        }
    }

    private func cancel() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        isPaused = false
        isFinished = false
        remaining = 0
        accumulatedRemaining = 0
        endDate = nil
    }

    // MARK: - Formatting

    private func formatRemaining() -> String {
        let r = max(0, isRunning ? remaining : accumulatedRemaining)
        let h = Int(r) / 3600
        let m = (Int(r) % 3600) / 60
        let s = Int(r) % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }
}

#Preview {
    TimerView()
        .preferredColorScheme(.dark)
}
