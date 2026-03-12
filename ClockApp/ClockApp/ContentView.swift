import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            WorldClockView()
                .tabItem {
                    Label("世界時計", systemImage: "globe")
                }
            AlarmView()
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
        .accentColor(.orange)
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
