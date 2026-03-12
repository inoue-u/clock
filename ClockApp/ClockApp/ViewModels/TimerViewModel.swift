import Foundation
import Combine
import UserNotifications

final class TimerViewModel: ObservableObject {
    @Published var selectedHours = 0
    @Published var selectedMinutes = 0
    @Published var selectedSeconds = 0
    @Published var remainingTime: TimeInterval = 0
    @Published var state: TimerState = .idle

    enum TimerState {
        case idle, running, paused, finished
    }

    private var endDate: Date?
    private var pausedRemaining: TimeInterval = 0
    private var timer: AnyCancellable?
    private let notificationID = "timer-notification"

    var totalSelectedTime: TimeInterval {
        TimeInterval(selectedHours * 3600 + selectedMinutes * 60 + selectedSeconds)
    }

    func start() {
        let total: TimeInterval
        if state == .paused {
            total = pausedRemaining
        } else {
            total = totalSelectedTime
            guard total > 0 else { return }
        }
        endDate = Date().addingTimeInterval(total)
        remainingTime = total
        state = .running
        scheduleNotification(after: total)

        timer = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, let end = self.endDate else { return }
                let remaining = end.timeIntervalSince(Date())
                if remaining <= 0 {
                    self.remainingTime = 0
                    self.state = .finished
                    self.timer?.cancel()
                    self.timer = nil
                } else {
                    self.remainingTime = remaining
                }
            }
    }

    func pause() {
        guard state == .running else { return }
        pausedRemaining = remainingTime
        timer?.cancel()
        timer = nil
        endDate = nil
        state = .paused
        cancelNotification()
    }

    func cancel() {
        timer?.cancel()
        timer = nil
        endDate = nil
        remainingTime = 0
        pausedRemaining = 0
        state = .idle
        cancelNotification()
    }

    func resume() {
        start()
    }

    private func scheduleNotification(after interval: TimeInterval) {
        cancelNotification()
        let content = UNMutableNotificationContent()
        content.title = "タイマー終了"
        content.body = "タイマーが終了しました"
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func cancelNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
    }

    static func format(_ interval: TimeInterval) -> String {
        let total = Int(ceil(interval))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        } else {
            return String(format: "%02d:%02d", m, s)
        }
    }
}
