import Foundation

struct WorldClock: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var timeZoneIdentifier: String
    var cityName: String

    var timeZone: TimeZone {
        TimeZone(identifier: timeZoneIdentifier) ?? .current
    }

    var currentTime: Date { Date() }

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeZone = timeZone
        formatter.dateFormat = "h:mm"
        return formatter.string(from: Date())
    }

    var amPm: String {
        let formatter = DateFormatter()
        formatter.timeZone = timeZone
        formatter.dateFormat = "a"
        return formatter.string(from: Date())
    }

    var dayDifference: String {
        let localCal = Calendar.current
        let localDay = localCal.component(.day, from: Date())
        var cal = Calendar.current
        cal.timeZone = timeZone
        let remoteDay = cal.component(.day, from: Date())
        let diff = remoteDay - localDay
        if diff == 0 { return "今日" }
        if diff == 1 || diff == -6 { return "明日" }
        if diff == -1 || diff == 6 { return "昨日" }
        return diff > 0 ? "+\(diff)日" : "\(diff)日"
    }

    static let popularCities: [(city: String, tzID: String)] = [
        ("東京", "Asia/Tokyo"),
        ("大阪", "Asia/Tokyo"),
        ("ソウル", "Asia/Seoul"),
        ("北京", "Asia/Shanghai"),
        ("上海", "Asia/Shanghai"),
        ("香港", "Asia/Hong_Kong"),
        ("シンガポール", "Asia/Singapore"),
        ("バンコク", "Asia/Bangkok"),
        ("ドバイ", "Asia/Dubai"),
        ("ムンバイ", "Asia/Kolkata"),
        ("モスクワ", "Europe/Moscow"),
        ("パリ", "Europe/Paris"),
        ("ベルリン", "Europe/Berlin"),
        ("ローマ", "Europe/Rome"),
        ("ロンドン", "Europe/London"),
        ("ニューヨーク", "America/New_York"),
        ("シカゴ", "America/Chicago"),
        ("ダラス", "America/Chicago"),
        ("デンバー", "America/Denver"),
        ("ロサンゼルス", "America/Los_Angeles"),
        ("シアトル", "America/Los_Angeles"),
        ("バンクーバー", "America/Vancouver"),
        ("トロント", "America/Toronto"),
        ("メキシコシティ", "America/Mexico_City"),
        ("サンパウロ", "America/Sao_Paulo"),
        ("シドニー", "Australia/Sydney"),
        ("メルボルン", "Australia/Melbourne"),
        ("オークランド", "Pacific/Auckland"),
        ("ホノルル", "Pacific/Honolulu"),
        ("アンカレジ", "America/Anchorage"),
    ]
}
