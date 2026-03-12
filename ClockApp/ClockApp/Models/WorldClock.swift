import Foundation

struct WorldClock: Identifiable, Codable, Equatable {
    var id: UUID
    var timeZoneIdentifier: String
    var cityName: String

    init(id: UUID = UUID(), timeZoneIdentifier: String, cityName: String) {
        self.id = id
        self.timeZoneIdentifier = timeZoneIdentifier
        self.cityName = cityName
    }

    var timeZone: TimeZone {
        TimeZone(identifier: timeZoneIdentifier) ?? .current
    }

    func currentTime(from date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.timeZone = timeZone
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

    func dayDescription(from date: Date = Date()) -> String {
        let localCalendar = Calendar.current
        let remoteCalendar = Calendar(identifier: .gregorian)
        var cal = remoteCalendar
        cal.timeZone = timeZone

        let localDay = localCalendar.startOfDay(for: date)
        let remoteDay = cal.startOfDay(for: date)
        let diff = cal.dateComponents([.day], from: localDay, to: remoteDay).day ?? 0
        switch diff {
        case 1:  return "明日"
        case -1: return "昨日"
        default: return "今日"
        }
    }

    func utcOffsetString() -> String {
        let seconds = timeZone.secondsFromGMT()
        let hours = seconds / 3600
        let minutes = abs(seconds % 3600) / 60
        if minutes == 0 {
            return String(format: "UTC%+d", hours)
        } else {
            return String(format: "UTC%+d:%02d", hours, minutes)
        }
    }

    static let presets: [WorldClock] = [
        WorldClock(timeZoneIdentifier: "Asia/Tokyo", cityName: "東京"),
        WorldClock(timeZoneIdentifier: "America/New_York", cityName: "ニューヨーク"),
        WorldClock(timeZoneIdentifier: "America/Los_Angeles", cityName: "ロサンゼルス"),
        WorldClock(timeZoneIdentifier: "Europe/London", cityName: "ロンドン"),
        WorldClock(timeZoneIdentifier: "Europe/Paris", cityName: "パリ"),
        WorldClock(timeZoneIdentifier: "Asia/Shanghai", cityName: "上海"),
        WorldClock(timeZoneIdentifier: "Asia/Seoul", cityName: "ソウル"),
        WorldClock(timeZoneIdentifier: "Asia/Singapore", cityName: "シンガポール"),
        WorldClock(timeZoneIdentifier: "Australia/Sydney", cityName: "シドニー"),
        WorldClock(timeZoneIdentifier: "Asia/Dubai", cityName: "ドバイ"),
        WorldClock(timeZoneIdentifier: "Asia/Hong_Kong", cityName: "香港"),
        WorldClock(timeZoneIdentifier: "America/Chicago", cityName: "シカゴ"),
        WorldClock(timeZoneIdentifier: "America/Denver", cityName: "デンバー"),
        WorldClock(timeZoneIdentifier: "Pacific/Honolulu", cityName: "ホノルル"),
        WorldClock(timeZoneIdentifier: "Europe/Berlin", cityName: "ベルリン"),
        WorldClock(timeZoneIdentifier: "Europe/Moscow", cityName: "モスクワ"),
        WorldClock(timeZoneIdentifier: "Asia/Kolkata", cityName: "ムンバイ"),
        WorldClock(timeZoneIdentifier: "Asia/Bangkok", cityName: "バンコク"),
        WorldClock(timeZoneIdentifier: "Africa/Cairo", cityName: "カイロ"),
        WorldClock(timeZoneIdentifier: "America/Sao_Paulo", cityName: "サンパウロ"),
    ]
}
