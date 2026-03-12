import Foundation

/// App Group identifier – must match the one registered in the Apple Developer portal.
let appGroupIdentifier = "group.com.example.ClockApp"

enum SharedDataKey {
    static let alarms = "alarms"
}

final class SharedDataStore {
    static let shared = SharedDataStore()
    private init() {}

    private var userDefaults: UserDefaults {
        UserDefaults(suiteName: appGroupIdentifier) ?? .standard
    }

    func saveAlarms(_ alarms: [Alarm]) {
        if let data = try? JSONEncoder().encode(alarms) {
            userDefaults.set(data, forKey: SharedDataKey.alarms)
        }
    }

    func loadAlarms() -> [Alarm] {
        guard let data = userDefaults.data(forKey: SharedDataKey.alarms),
              let alarms = try? JSONDecoder().decode([Alarm].self, from: data) else {
            return []
        }
        return alarms
    }

    /// 次に鳴るアラームを返す
    func nextAlarm() -> Alarm? {
        let alarms = loadAlarms()
        return alarms
            .compactMap { alarm -> (Alarm, Date)? in
                guard let date = alarm.nextFireDate else { return nil }
                return (alarm, date)
            }
            .min(by: { $0.1 < $1.1 })
            .map { $0.0 }
    }
}
