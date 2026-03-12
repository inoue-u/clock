import SwiftUI

struct StopwatchView: View {
    @State private var elapsed: TimeInterval = 0
    @State private var lapStart: TimeInterval = 0
    @State private var isRunning = false
    @State private var laps: [TimeInterval] = []
    @State private var timer: Timer? = nil
    @State private var startDate: Date? = nil
    @State private var accumulatedTime: TimeInterval = 0

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Analog clock display
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                        .frame(width: 280, height: 280)

                    // Tick marks
                    ForEach(0..<60) { i in
                        Rectangle()
                            .fill(Color.gray.opacity(0.5))
                            .frame(width: i % 5 == 0 ? 2 : 1, height: i % 5 == 0 ? 12 : 6)
                            .offset(y: -127)
                            .rotationEffect(.degrees(Double(i) * 6))
                    }

                    // Lap hand (orange)
                    lapHand

                    // Main hand (white)
                    mainHand

                    // Center dot
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 10, height: 10)

                    // Digital display
                    VStack {
                        Spacer()
                        Text(format(lapElapsed))
                            .font(.system(size: 16, weight: .light, design: .monospaced))
                            .foregroundColor(.orange)
                            .padding(.bottom, 60)
                    }
                    .frame(width: 280, height: 280)
                }
                .padding(.top, 20)

                // Main digital time
                Text(format(elapsed))
                    .font(.system(size: 72, weight: .thin, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(.top, 20)

                // Buttons
                HStack(spacing: 60) {
                    // Lap/Reset button
                    Button(action: lapOrReset) {
                        ZStack {
                            Circle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 80, height: 80)
                            Text(isRunning ? "ラップ" : (elapsed > 0 ? "リセット" : "ラップ"))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(isRunning || elapsed > 0 ? .white : .gray)
                        }
                    }
                    .disabled(!isRunning && elapsed == 0)

                    // Start/Stop button
                    Button(action: startStop) {
                        ZStack {
                            Circle()
                                .fill(isRunning ? Color.red.opacity(0.3) : Color.green.opacity(0.3))
                                .frame(width: 80, height: 80)
                            Text(isRunning ? "停止" : "開始")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(isRunning ? .red : .green)
                        }
                    }
                }
                .padding(.top, 30)

                // Laps list
                if !laps.isEmpty {
                    Divider()
                        .padding(.top, 20)

                    List {
                        ForEach(Array(laps.enumerated().reversed()), id: \.offset) { idx, lap in
                            HStack {
                                Text("ラップ \(idx + 1)")
                                    .foregroundColor(lapColor(idx))
                                Spacer()
                                Text(format(lap))
                                    .font(.system(.body, design: .monospaced))
                                    .foregroundColor(lapColor(idx))
                            }
                        }
                    }
                    .listStyle(.plain)
                }

                Spacer()
            }
            .navigationTitle("ストップウォッチ")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Computed

    private var lapElapsed: TimeInterval {
        elapsed - laps.reduce(0, +)
    }

    private var mainHand: some View {
        let angle = (elapsed.truncatingRemainder(dividingBy: 60)) / 60.0 * 360.0
        return Rectangle()
            .fill(Color.white)
            .frame(width: 2, height: 110)
            .offset(y: -55)
            .rotationEffect(.degrees(angle))
    }

    private var lapHand: some View {
        let lapTotal = laps.reduce(0, +)
        let lapAngle = (lapTotal.truncatingRemainder(dividingBy: 60)) / 60.0 * 360.0
        return Rectangle()
            .fill(Color.orange)
            .frame(width: 2, height: 90)
            .offset(y: -45)
            .rotationEffect(.degrees(lapAngle))
    }

    // MARK: - Actions

    private func startStop() {
        if isRunning {
            timer?.invalidate()
            timer = nil
            accumulatedTime = elapsed
            startDate = nil
            isRunning = false
        } else {
            startDate = Date()
            timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { _ in
                guard let start = startDate else { return }
                elapsed = accumulatedTime + Date().timeIntervalSince(start)
            }
            isRunning = true
        }
    }

    private func lapOrReset() {
        if isRunning {
            laps.append(lapElapsed)
        } else {
            timer?.invalidate()
            timer = nil
            elapsed = 0
            accumulatedTime = 0
            startDate = nil
            laps = []
        }
    }

    private func lapColor(_ idx: Int) -> Color {
        guard laps.count > 1 else { return .white }
        let best = laps.min()!
        let worst = laps.max()!
        if laps[idx] == best { return .green }
        if laps[idx] == worst { return .red }
        return .white
    }

    private func format(_ interval: TimeInterval) -> String {
        let total = max(0, interval)
        let minutes = Int(total) / 60
        let seconds = Int(total) % 60
        let hundredths = Int((total - floor(total)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, hundredths)
    }
}

#Preview {
    StopwatchView()
        .preferredColorScheme(.dark)
}
