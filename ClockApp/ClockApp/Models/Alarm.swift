import Foundation

struct Alarm: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var hour: Int
    var minute: Int
    var label: String
    var isEnabled: Bool
    var repeatDays: Set<Int> // 0=Sun, 1=Mon, ..., 6=Sat
    var snoozeEnabled: Bool
    var soundName: String

    var timeString: String {
        String(format: "%02d:%02d", hour, minute)
    }

    var displayTime: String {
        let h = hour % 12 == 0 ? 12 : hour % 12
        let period = hour < 12 ? "AM" : "PM"
        return String(format: "%d:%02d %@", h, minute, period)
    }

    var repeatLabel: String {
        if repeatDays.isEmpty { return "なし" }
        if repeatDays.count == 7 { return "毎日" }
        let weekdays = Set([1, 2, 3, 4, 5])
        let weekend = Set([0, 6])
        if repeatDays == weekdays { return "平日" }
        if repeatDays == weekend { return "週末" }
        let dayNames = ["日", "月", "火", "水", "木", "金", "土"]
        return repeatDays.sorted().map { dayNames[$0] }.joined(separator: "、")
    }

    var nextFireDate: Date? {
        var cal = Calendar.current
        cal.timeZone = TimeZone.current
        var components = cal.dateComponents([.year, .month, .day, .weekday], from: Date())
        components.hour = hour
        components.minute = minute
        components.second = 0
        guard var date = cal.date(from: components) else { return nil }
        if date <= Date() {
            date = cal.date(byAdding: .day, value: 1, to: date) ?? date
        }
        if repeatDays.isEmpty { return date }
        for _ in 0..<7 {
            let wd = (cal.component(.weekday, from: date) - 1)
            if repeatDays.contains(wd) { return date }
            date = cal.date(byAdding: .day, value: 1, to: date) ?? date
        }
        return nil
    }
}

// MARK: - Persistence with App Group
extension Alarm {
    static let appGroupID = "group.com.example.clockapp"
    static let userDefaultsKey = "savedAlarms"

    static func loadAll() -> [Alarm] {
        let defaults = UserDefaults(suiteName: appGroupID) ?? .standard
        guard let data = defaults.data(forKey: userDefaultsKey),
              let alarms = try? JSONDecoder().decode([Alarm].self, from: data) else {
            return []
        }
        return alarms
    }

    static func saveAll(_ alarms: [Alarm]) {
        let defaults = UserDefaults(suiteName: appGroupID) ?? .standard
        if let data = try? JSONEncoder().encode(alarms) {
            defaults.set(data, forKey: userDefaultsKey)
        }
    }

    static func nextEnabledAlarm(from alarms: [Alarm]) -> Alarm? {
        alarms
            .filter { $0.isEnabled }
            .compactMap { alarm -> (Alarm, Date)? in
                guard let date = alarm.nextFireDate else { return nil }
                return (alarm, date)
            }
            .min(by: { $0.1 < $1.1 })
            .map { $0.0 }
    }
}
