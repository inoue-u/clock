import Foundation
import Combine

final class WorldClockViewModel: ObservableObject {
    @Published var clocks: [WorldClock] = []
    @Published var currentTime = Date()

    private var timer: AnyCancellable?
    private let saveKey = "worldClocks"

    init() {
        clocks = load()
        startTimer()
    }

    private func startTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] date in
                self?.currentTime = date
            }
    }

    func addClock(_ clock: WorldClock) {
        guard !clocks.contains(where: { $0.timeZoneIdentifier == clock.timeZoneIdentifier }) else { return }
        clocks.append(clock)
        save()
    }

    func deleteClock(at offsets: IndexSet) {
        clocks.remove(atOffsets: offsets)
        save()
    }

    func moveClock(from source: IndexSet, to destination: Int) {
        clocks.move(fromOffsets: source, toOffset: destination)
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(clocks) {
            UserDefaults.standard.set(data, forKey: saveKey)
        }
    }

    private func load() -> [WorldClock] {
        guard let data = UserDefaults.standard.data(forKey: saveKey),
              let saved = try? JSONDecoder().decode([WorldClock].self, from: data) else {
            return [WorldClock(timeZoneIdentifier: "Asia/Tokyo", cityName: "東京")]
        }
        return saved
    }
}
