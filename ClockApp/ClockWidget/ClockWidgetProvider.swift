import WidgetKit
import Foundation

struct AlarmEntry: TimelineEntry {
    let date: Date
    let nextAlarm: Alarm?
    let nextFireDate: Date?
}

struct ClockWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> AlarmEntry {
        let sample = Alarm(hour: 7, minute: 0, label: "起床", repeatDays: [.monday, .tuesday, .wednesday, .thursday, .friday])
        return AlarmEntry(date: Date(), nextAlarm: sample, nextFireDate: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (AlarmEntry) -> Void) {
        let entry = makeEntry()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AlarmEntry>) -> Void) {
        let entry = makeEntry()
        // 次のアラーム時刻の直後に再更新、それ以外は1時間後
        let nextUpdate: Date
        if let fire = entry.nextFireDate {
            nextUpdate = fire.addingTimeInterval(60)
        } else {
            nextUpdate = Date().addingTimeInterval(3600)
        }
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func makeEntry() -> AlarmEntry {
        let alarm = SharedDataStore.shared.nextAlarm()
        return AlarmEntry(
            date: Date(),
            nextAlarm: alarm,
            nextFireDate: alarm?.nextFireDate
        )
    }
}
