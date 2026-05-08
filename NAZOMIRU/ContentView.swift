import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("ホーム", systemImage: "person.circle.fill") {
                ProfileView()
            }
            Tab("ナゾを解く", systemImage: "questionmark.bubble.fill") {
                PlayView()
            }
            Tab("ランキング", systemImage: "chart.bar.fill") {
                RankingView()
            }
            Tab("ナゾを投稿", systemImage: "pencil.and.list.clipboard") {
                CreateMysteryView()
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(UserStore())
}
