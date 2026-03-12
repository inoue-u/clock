import Foundation

enum Weekday: Int, Codable, CaseIterable, Identifiable {
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday

    var id: Int { rawValue }

    var shortName: String {
        switch self {
        case .sunday:    return "日"
        case .monday:    return "月"
        case .tuesday:   return "火"
        case .wednesday: return "水"
        case .thursday:  return "木"
        case .friday:    return "金"
        case .saturday:  return "土"
        }
    }

    var fullName: String {
        switch self {
        case .sunday:    return "毎週日曜日"
        case .monday:    return "毎週月曜日"
        case .tuesday:   return "毎週火曜日"
        case .wednesday: return "毎週水曜日"
        case .thursday:  return "毎週木曜日"
        case .friday:    return "毎週金曜日"
        case .saturday:  return "毎週土曜日"
        }
    }
}

struct Alarm: Identifiable, Codable, Equatable {
    var id: UUID
    var hour: Int
    var minute: Int
    var label: String
    var isEnabled: Bool
    var repeatDays: [Weekday]
    var snoozeEnabled: Bool
    var soundName: String

    init(
        id: UUID = UUID(),
        hour: Int,
        minute: Int,
        label: String = "アラーム",
        isEnabled: Bool = true,
        repeatDays: [Weekday] = [],
        snoozeEnabled: Bool = true,
        soundName: String = "レーダー"
    ) {
        self.id = id
        self.hour = hour
        self.minute = minute
        self.label = label
        self.isEnabled = isEnabled
        self.repeatDays = repeatDays
        self.snoozeEnabled = snoozeEnabled
        self.soundName = soundName
    }

    var timeString: String {
        String(format: "%02d:%02d", hour, minute)
    }

    var repeatDescription: String {
        if repeatDays.isEmpty {
            return "繰り返しなし"
        }
        let sorted = repeatDays.sorted { $0.rawValue < $1.rawValue }
        if sorted.count == 7 {
            return "毎日"
        }
        let weekdaySet = Set(sorted.map { $0.rawValue })
        if weekdaySet == Set([2, 3, 4, 5, 6]) {
            return "平日"
        }
        if weekdaySet == Set([1, 7]) {
            return "週末"
        }
        return sorted.map { $0.shortName }.joined(separator: " ")
    }

    /// 次回アラームが鳴る Date を返す（無効の場合は nil）
    var nextFireDate: Date? {
        guard isEnabled else { return nil }
        let calendar = Calendar.current
        let now = Date()
        var components = calendar.dateComponents([.year, .month, .day], from: now)
        components.hour = hour
        components.minute = minute
        components.second = 0

        guard let todayFire = calendar.date(from: components) else { return nil }

        if repeatDays.isEmpty {
            if todayFire > now {
                return todayFire
            } else {
                return calendar.date(byAdding: .day, value: 1, to: todayFire)
            }
        }

        for offset in 0..<8 {
            guard let candidate = calendar.date(byAdding: .day, value: offset, to: todayFire) else { continue }
            if candidate <= now { continue }
            let weekday = calendar.component(.weekday, from: candidate)
            if repeatDays.contains(where: { $0.rawValue == weekday }) {
                return candidate
            }
        }
        return nil
    }
}
