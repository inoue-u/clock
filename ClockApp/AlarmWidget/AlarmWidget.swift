import WidgetKit
import SwiftUI

// MARK: - Shared Alarm Model (duplicated for widget target)

struct WidgetAlarm: Codable {
    var id: UUID
    var hour: Int
    var minute: Int
    var label: String
    var isEnabled: Bool
    var repeatDays: Set<Int>
    var snoozeEnabled: Bool
    var soundName: String

    var displayTime: String {
        let h = hour % 12 == 0 ? 12 : hour % 12
        let period = hour < 12 ? "AM" : "PM"
        return String(format: "%d:%02d %@", h, minute, period)
    }

    var nextFireDate: Date? {
        var cal = Calendar.current
        cal.timeZone = TimeZone.current
        var components = cal.dateComponents([.year, .month, .day], from: Date())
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

// MARK: - Data Provider

struct AlarmEntry: TimelineEntry {
    let date: Date
    let nextAlarm: WidgetAlarm?
    let nextFireDate: Date?
}

struct AlarmTimelineProvider: TimelineProvider {
    static let appGroupID = "group.com.example.clockapp"
    static let userDefaultsKey = "savedAlarms"

    func placeholder(in context: Context) -> AlarmEntry {
        AlarmEntry(
            date: Date(),
            nextAlarm: WidgetAlarm(
                id: UUID(), hour: 7, minute: 0,
                label: "モーニング", isEnabled: true,
                repeatDays: [], snoozeEnabled: true, soundName: "デフォルト"
            ),
            nextFireDate: Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: Date())
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (AlarmEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AlarmEntry>) -> Void) {
        let entry = makeEntry()
        // Refresh every 15 minutes or at alarm fire time
        var refreshDate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        if let fire = entry.nextFireDate, fire > Date() {
            refreshDate = min(refreshDate, fire)
        }
        let timeline = Timeline(entries: [entry], policy: .after(refreshDate))
        completion(timeline)
    }

    private func makeEntry() -> AlarmEntry {
        let alarms = loadAlarms()
        let enabled = alarms.filter { $0.isEnabled }
        let next = enabled
            .compactMap { a -> (WidgetAlarm, Date)? in
                guard let d = a.nextFireDate else { return nil }
                return (a, d)
            }
            .min(by: { $0.1 < $1.1 })

        return AlarmEntry(
            date: Date(),
            nextAlarm: next?.0,
            nextFireDate: next?.1
        )
    }

    private func loadAlarms() -> [WidgetAlarm] {
        let defaults = UserDefaults(suiteName: Self.appGroupID) ?? .standard
        guard let data = defaults.data(forKey: Self.userDefaultsKey),
              let alarms = try? JSONDecoder().decode([WidgetAlarm].self, from: data)
        else { return [] }
        return alarms
    }
}

// MARK: - Widget Views

struct AlarmWidgetSmallView: View {
    let entry: AlarmEntry

    var body: some View {
        ZStack {
            Color.black
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "alarm.fill")
                        .foregroundColor(.orange)
                        .font(.caption)
                    Text("アラーム")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Spacer()
                }
                Spacer()
                if let alarm = entry.nextAlarm {
                    Text(alarm.displayTime)
                        .font(.system(size: 28, weight: .thin, design: .default))
                        .foregroundColor(.white)
                        .minimumScaleFactor(0.5)
                    if !alarm.label.isEmpty {
                        Text(alarm.label)
                            .font(.caption)
                            .foregroundColor(.orange)
                            .lineLimit(1)
                    }
                    if let fire = entry.nextFireDate {
                        Text(relativeTime(fire))
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                } else {
                    Text("アラームなし")
                        .font(.callout)
                        .foregroundColor(.gray)
                }
                Spacer()
            }
            .padding(12)
        }
    }

    private func relativeTime(_ date: Date) -> String {
        let diff = date.timeIntervalSince(Date())
        let h = Int(diff) / 3600
        let m = (Int(diff) % 3600) / 60
        if h > 0 { return "\(h)時間\(m)分後" }
        return "\(m)分後"
    }
}

struct AlarmWidgetMediumView: View {
    let entry: AlarmEntry

    var body: some View {
        ZStack {
            Color.black
            HStack(spacing: 20) {
                // Left: clock icon area
                VStack {
                    Image(systemName: "alarm.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.orange)
                    Text("アラーム")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .frame(width: 80)

                Divider()
                    .background(Color.gray.opacity(0.5))

                // Right: alarm info
                VStack(alignment: .leading, spacing: 6) {
                    if let alarm = entry.nextAlarm {
                        Text("次のアラーム")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Text(alarm.displayTime)
                            .font(.system(size: 36, weight: .thin))
                            .foregroundColor(.white)
                        if !alarm.label.isEmpty {
                            Text(alarm.label)
                                .font(.callout)
                                .foregroundColor(.orange)
                        }
                        if let fire = entry.nextFireDate {
                            Text(relativeTime(fire))
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    } else {
                        Text("アラームなし")
                            .font(.title3)
                            .foregroundColor(.gray)
                        Text("タップしてアラームを追加")
                            .font(.caption)
                            .foregroundColor(.gray.opacity(0.7))
                    }
                }
                Spacer()
            }
            .padding(16)
        }
    }

    private func relativeTime(_ date: Date) -> String {
        let diff = date.timeIntervalSince(Date())
        let h = Int(diff) / 3600
        let m = (Int(diff) % 3600) / 60
        if h > 0 { return "\(h)時間\(m)分後" }
        return "\(m)分後"
    }
}

struct AlarmWidgetLargeView: View {
    let entry: AlarmEntry

    var body: some View {
        ZStack {
            Color.black
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "alarm.fill")
                        .foregroundColor(.orange)
                    Text("アラーム")
                        .foregroundColor(.gray)
                        .font(.callout)
                    Spacer()
                    Text("時計")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Divider()
                    .background(Color.gray.opacity(0.3))

                if let alarm = entry.nextAlarm {
                    Text("次のアラーム")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text(alarm.displayTime)
                        .font(.system(size: 56, weight: .thin))
                        .foregroundColor(.white)
                    if !alarm.label.isEmpty {
                        Label(alarm.label, systemImage: "tag")
                            .font(.callout)
                            .foregroundColor(.orange)
                    }
                    if let fire = entry.nextFireDate {
                        Label(relativeTime(fire), systemImage: "clock.arrow.circlepath")
                            .font(.callout)
                            .foregroundColor(.gray)
                    }
                } else {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "alarm")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)
                        Text("アラームなし")
                            .font(.title3)
                            .foregroundColor(.gray)
                        Text("タップしてアラームを追加")
                            .font(.caption)
                            .foregroundColor(.gray.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity)
                }
                Spacer()
            }
            .padding(16)
        }
    }

    private func relativeTime(_ date: Date) -> String {
        let diff = date.timeIntervalSince(Date())
        let h = Int(diff) / 3600
        let m = (Int(diff) % 3600) / 60
        if h > 24 {
            let days = h / 24
            return "\(days)日後"
        }
        if h > 0 { return "\(h)時間\(m)分後" }
        return "\(m)分後"
    }
}

// MARK: - Widget Entry View (dispatcher)

struct AlarmWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: AlarmEntry

    var body: some View {
        switch family {
        case .systemSmall:
            AlarmWidgetSmallView(entry: entry)
        case .systemMedium:
            AlarmWidgetMediumView(entry: entry)
        case .systemLarge:
            AlarmWidgetLargeView(entry: entry)
        default:
            AlarmWidgetSmallView(entry: entry)
        }
    }
}

// MARK: - Widget Definition

struct AlarmWidget: Widget {
    let kind: String = "AlarmWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AlarmTimelineProvider()) { entry in
            AlarmWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("アラームウィジェット")
        .description("次に設定されたアラームの時刻を表示します")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Widget Bundle

@main
struct AlarmWidgetBundle: WidgetBundle {
    var body: some Widget {
        AlarmWidget()
    }
}

// MARK: - Previews

#Preview("Small", as: .systemSmall) {
    AlarmWidget()
} timeline: {
    AlarmEntry(
        date: Date(),
        nextAlarm: WidgetAlarm(
            id: UUID(), hour: 7, minute: 30,
            label: "モーニング", isEnabled: true,
            repeatDays: [1, 2, 3, 4, 5], snoozeEnabled: true, soundName: "デフォルト"
        ),
        nextFireDate: Calendar.current.date(bySettingHour: 7, minute: 30, second: 0, of: Date())
    )
}

#Preview("Medium", as: .systemMedium) {
    AlarmWidget()
} timeline: {
    AlarmEntry(
        date: Date(),
        nextAlarm: WidgetAlarm(
            id: UUID(), hour: 7, minute: 30,
            label: "モーニング", isEnabled: true,
            repeatDays: [], snoozeEnabled: true, soundName: "デフォルト"
        ),
        nextFireDate: Calendar.current.date(bySettingHour: 7, minute: 30, second: 0, of: Date())
    )
}

#Preview("No Alarm", as: .systemSmall) {
    AlarmWidget()
} timeline: {
    AlarmEntry(date: Date(), nextAlarm: nil, nextFireDate: nil)
}
