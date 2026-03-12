import Foundation
import Combine

final class StopwatchViewModel: ObservableObject {
    @Published var displayTime: TimeInterval = 0
    @Published var laps: [LapRecord] = []
    @Published var isRunning = false

    private var startDate: Date?
    private var accumulatedTime: TimeInterval = 0
    private var timer: AnyCancellable?

    struct LapRecord: Identifiable {
        let id: Int
        let lapTime: TimeInterval
        let totalTime: TimeInterval
    }

    var fastestLapIndex: Int? {
        guard laps.count >= 2 else { return nil }
        return laps.indices.min(by: { laps[$0].lapTime < laps[$1].lapTime })
    }

    var slowestLapIndex: Int? {
        guard laps.count >= 2 else { return nil }
        return laps.indices.max(by: { laps[$0].lapTime < laps[$1].lapTime })
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        startDate = Date()
        timer = Timer.publish(every: 0.01, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, let start = self.startDate else { return }
                self.displayTime = self.accumulatedTime + Date().timeIntervalSince(start)
            }
    }

    func stop() {
        guard isRunning else { return }
        isRunning = false
        if let start = startDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }
        startDate = nil
        timer?.cancel()
        timer = nil
    }

    func lap() {
        guard isRunning else {
            reset()
            return
        }
        let total = displayTime
        let previous = laps.first?.totalTime ?? 0
        let lapTime = total - previous
        let record = LapRecord(id: laps.count + 1, lapTime: lapTime, totalTime: total)
        laps.insert(record, at: 0)
    }

    func reset() {
        stop()
        displayTime = 0
        accumulatedTime = 0
        laps = []
    }

    static func format(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        let centiseconds = Int((interval - floor(interval)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, centiseconds)
    }
}
