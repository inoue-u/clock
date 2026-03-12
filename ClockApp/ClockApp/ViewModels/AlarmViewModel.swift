import Foundation
import UserNotifications
import WidgetKit

final class AlarmViewModel: ObservableObject {
    @Published var alarms: [Alarm] = []

    init() {
        alarms = SharedDataStore.shared.loadAlarms()
        requestNotificationPermission()
    }

    // MARK: - CRUD

    func addAlarm(_ alarm: Alarm) {
        alarms.append(alarm)
        save()
        scheduleNotification(for: alarm)
    }

    func updateAlarm(_ alarm: Alarm) {
        if let index = alarms.firstIndex(where: { $0.id == alarm.id }) {
            alarms[index] = alarm
            save()
            cancelNotification(for: alarm)
            if alarm.isEnabled {
                scheduleNotification(for: alarm)
            }
        }
    }

    func deleteAlarm(at offsets: IndexSet) {
        let toDelete = offsets.map { alarms[$0] }
        alarms.remove(atOffsets: offsets)
        save()
        toDelete.forEach { cancelNotification(for: $0) }
    }

    func toggleAlarm(_ alarm: Alarm) {
        var updated = alarm
        updated.isEnabled.toggle()
        updateAlarm(updated)
    }

    // MARK: - Persistence

    private func save() {
        SharedDataStore.shared.saveAlarms(alarms)
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Notifications

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    private func scheduleNotification(for alarm: Alarm) {
        guard alarm.isEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = alarm.label.isEmpty ? "アラーム" : alarm.label
        content.body = alarm.timeString
        content.sound = UNNotificationSound(named: UNNotificationSoundName(rawValue: "\(alarm.soundName).caf"))

        let center = UNUserNotificationCenter.current()

        if alarm.repeatDays.isEmpty {
            var components = DateComponents()
            components.hour = alarm.hour
            components.minute = alarm.minute
            components.second = 0
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(
                identifier: alarm.id.uuidString,
                content: content,
                trigger: trigger
            )
            center.add(request)
        } else {
            for weekday in alarm.repeatDays {
                var components = DateComponents()
                components.hour = alarm.hour
                components.minute = alarm.minute
                components.second = 0
                components.weekday = weekday.rawValue
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
                let request = UNNotificationRequest(
                    identifier: "\(alarm.id.uuidString)-\(weekday.rawValue)",
                    content: content,
                    trigger: trigger
                )
                center.add(request)
            }
        }
    }

    private func cancelNotification(for alarm: Alarm) {
        let center = UNUserNotificationCenter.current()
        var identifiers = [alarm.id.uuidString]
        for weekday in Weekday.allCases {
            identifiers.append("\(alarm.id.uuidString)-\(weekday.rawValue)")
        }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    // MARK: - Helpers

    var nextAlarm: Alarm? {
        alarms
            .compactMap { alarm -> (Alarm, Date)? in
                guard let date = alarm.nextFireDate else { return nil }
                return (alarm, date)
            }
            .min(by: { $0.1 < $1.1 })
            .map { $0.0 }
    }
}
