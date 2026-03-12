import SwiftUI
import WidgetKit

struct ClockWidgetEntryView: View {
    let entry: AlarmEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumView
        case .accessoryCircular:
            accessoryCircularView
        case .accessoryRectangular:
            accessoryRectangularView
        case .accessoryInline:
            accessoryInlineView
        default:
            mediumView
        }
    }

    // MARK: - Small Widget

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "alarm.fill")
                    .font(.caption2)
                Text("次のアラーム")
                    .font(.caption2)
            }
            .foregroundColor(.secondary)

            Spacer()

            if let alarm = entry.nextAlarm {
                Text(alarm.timeString)
                    .font(.system(size: 36, weight: .thin, design: .default))
                    .monospacedDigit()
                    .minimumScaleFactor(0.7)

                Text(alarm.label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)

                if let fire = entry.nextFireDate {
                    Text(relativeDescription(to: fire))
                        .font(.caption2)
                        .foregroundColor(.accentColor)
                }
            } else {
                Text("アラームなし")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .containerBackground(.background, for: .widget)
    }

    // MARK: - Medium Widget

    private var mediumView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 4) {
                    Image(systemName: "alarm.fill")
                        .font(.caption)
                    Text("次のアラーム")
                        .font(.caption)
                }
                .foregroundColor(.secondary)

                if let alarm = entry.nextAlarm {
                    Text(alarm.timeString)
                        .font(.system(size: 48, weight: .thin))
                        .monospacedDigit()

                    Text(alarm.label)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                } else {
                    Text("アラームなし")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            if let alarm = entry.nextAlarm {
                VStack(alignment: .trailing, spacing: 8) {
                    if let fire = entry.nextFireDate {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("残り時間")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text(relativeDescription(to: fire))
                                .font(.headline)
                                .foregroundColor(.accentColor)
                        }
                    }

                    if !alarm.repeatDays.isEmpty {
                        Text(alarm.repeatDescription)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
        .containerBackground(.background, for: .widget)
    }

    // MARK: - Accessory (Lock Screen / Watch)

    private var accessoryCircularView: some View {
        ZStack {
            AccessoryWidgetBackground()
            if let alarm = entry.nextAlarm {
                VStack(spacing: 0) {
                    Image(systemName: "alarm")
                        .font(.caption2)
                    Text(alarm.timeString)
                        .font(.system(size: 14, weight: .medium))
                        .monospacedDigit()
                        .minimumScaleFactor(0.7)
                }
            } else {
                Image(systemName: "alarm.fill")
                    .font(.title3)
            }
        }
        .containerBackground(.clear, for: .widget)
    }

    private var accessoryRectangularView: some View {
        HStack(spacing: 6) {
            Image(systemName: "alarm.fill")
                .font(.callout)
            if let alarm = entry.nextAlarm {
                VStack(alignment: .leading, spacing: 0) {
                    Text(alarm.timeString)
                        .font(.headline)
                        .monospacedDigit()
                    Text(alarm.label)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            } else {
                Text("アラームなし")
                    .font(.subheadline)
            }
        }
        .containerBackground(.clear, for: .widget)
    }

    private var accessoryInlineView: some View {
        Group {
            if let alarm = entry.nextAlarm {
                Label(alarm.timeString, systemImage: "alarm")
            } else {
                Label("アラームなし", systemImage: "alarm")
            }
        }
        .containerBackground(.clear, for: .widget)
    }

    // MARK: - Helpers

    private func relativeDescription(to date: Date) -> String {
        let diff = date.timeIntervalSince(Date())
        guard diff > 0 else { return "今" }

        let hours = Int(diff) / 3600
        let minutes = (Int(diff) % 3600) / 60

        if hours > 0 {
            return "\(hours)時間\(minutes)分後"
        } else if minutes > 0 {
            return "\(minutes)分後"
        } else {
            return "まもなく"
        }
    }
}
