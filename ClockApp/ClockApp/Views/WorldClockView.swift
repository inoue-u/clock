import SwiftUI

class WorldClockStore: ObservableObject {
    @Published var clocks: [WorldClock] = [] {
        didSet { save() }
    }

    private let key = "savedWorldClocks"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([WorldClock].self, from: data) {
            clocks = saved
        } else {
            // Default clocks
            clocks = [
                WorldClock(timeZoneIdentifier: "America/New_York", cityName: "ニューヨーク"),
                WorldClock(timeZoneIdentifier: "Europe/London", cityName: "ロンドン"),
                WorldClock(timeZoneIdentifier: "Asia/Tokyo", cityName: "東京"),
            ]
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(clocks) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func delete(at offsets: IndexSet) {
        clocks.remove(atOffsets: offsets)
    }

    func move(from source: IndexSet, to destination: Int) {
        clocks.move(fromOffsets: source, toOffset: destination)
    }

    func add(_ clock: WorldClock) {
        clocks.append(clock)
    }
}

struct WorldClockView: View {
    @StateObject private var store = WorldClockStore()
    @State private var showingSearch = false
    @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    @State private var now = Date()

    var body: some View {
        NavigationView {
            List {
                ForEach(store.clocks) { clock in
                    WorldClockRow(clock: clock, now: now)
                }
                .onDelete(perform: store.delete)
                .onMove(perform: store.move)
            }
            .listStyle(.plain)
            .navigationTitle("世界時計")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                        .foregroundColor(.orange)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingSearch = true }) {
                        Image(systemName: "plus")
                            .foregroundColor(.orange)
                    }
                }
            }
            .sheet(isPresented: $showingSearch) {
                CitySearchView(onAdd: { store.add($0) })
            }
            .onReceive(timer) { date in
                now = date
            }
        }
    }
}

struct WorldClockRow: View {
    let clock: WorldClock
    let now: Date

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(dayDiff)
                    .font(.caption)
                    .foregroundColor(.gray)
                Text(clock.cityName)
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
            }
            Spacer()
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text(timeStr)
                    .font(.system(size: 48, weight: .thin))
                    .foregroundColor(.white)
                Text(amPm)
                    .font(.title3)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 8)
    }

    private var timeStr: String {
        let f = DateFormatter()
        f.timeZone = clock.timeZone
        f.dateFormat = "h:mm"
        return f.string(from: now)
    }

    private var amPm: String {
        let f = DateFormatter()
        f.timeZone = clock.timeZone
        f.dateFormat = "a"
        return f.string(from: now)
    }

    private var dayDiff: String {
        let localCal = Calendar.current
        let localDay = localCal.component(.day, from: now)
        var cal = Calendar.current
        cal.timeZone = clock.timeZone
        let remoteDay = cal.component(.day, from: now)
        let diff = remoteDay - localDay
        if diff == 0 { return "今日" }
        if diff == 1 || diff == -6 { return "明日" }
        if diff == -1 || diff == 6 { return "昨日" }
        return diff > 0 ? "+\(diff)日" : "\(diff)日"
    }
}

struct CitySearchView: View {
    @Environment(\.dismiss) private var dismiss
    var onAdd: (WorldClock) -> Void
    @State private var searchText = ""

    private var filtered: [(city: String, tzID: String)] {
        if searchText.isEmpty { return WorldClock.popularCities }
        return WorldClock.popularCities.filter {
            $0.city.contains(searchText) || $0.tzID.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationView {
            List(filtered, id: \.city) { item in
                Button(action: {
                    onAdd(WorldClock(timeZoneIdentifier: item.tzID, cityName: item.city))
                    dismiss()
                }) {
                    Text(item.city)
                        .foregroundColor(.white)
                }
            }
            .listStyle(.plain)
            .searchable(text: $searchText, prompt: "都市または空港を検索")
            .navigationTitle("都市を選択")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") { dismiss() }
                        .foregroundColor(.orange)
                }
            }
        }
    }
}

#Preview {
    WorldClockView()
        .preferredColorScheme(.dark)
}
