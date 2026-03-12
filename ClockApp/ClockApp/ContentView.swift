import SwiftUI

struct ContentView: View {
    @StateObject private var alarmViewModel = AlarmViewModel()
    @StateObject private var worldClockViewModel = WorldClockViewModel()

    var body: some View {
        TabView {
            WorldClockView(viewModel: worldClockViewModel)
                .tabItem {
                    Label("世界時計", systemImage: "globe")
                }

            AlarmView(viewModel: alarmViewModel)
                .tabItem {
                    Label("アラーム", systemImage: "alarm")
                }

            StopwatchView()
                .tabItem {
                    Label("ストップウォッチ", systemImage: "stopwatch")
                }

            TimerView()
                .tabItem {
                    Label("タイマー", systemImage: "timer")
                }
        }
    }
}

#Preview {
    ContentView()
}
