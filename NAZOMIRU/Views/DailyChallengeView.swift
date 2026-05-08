import Combine
import SwiftUI

struct DailyChallengeView: View {
    private let puzzle: Puzzle = .dailyChallengeSample
    @State private var timeUntilNext: String = ""

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 52))
                        .foregroundStyle(.orange)
                    Text("デイリーチャレンジ")
                        .font(.title2.bold())
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                        Text("次の問題まで: \(timeUntilNext)")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .padding(.top)

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(puzzle.title)
                            .font(.headline)
                        Spacer()
                        DifficultyBadge(difficulty: puzzle.difficulty)
                    }
                    Text(puzzle.question)
                        .font(.body)
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal)

                NavigationLink {
                    GameView(puzzle: puzzle)
                } label: {
                    Label("挑戦する", systemImage: "play.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                .padding(.horizontal)

                Spacer()
            }
            .navigationTitle("デイリー")
            .onReceive(timer) { _ in timeUntilNext = formatCountdown() }
            .onAppear { timeUntilNext = formatCountdown() }
        }
    }

    private func formatCountdown() -> String {
        let calendar = Calendar.current
        let now = Date()
        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) else {
            return "--:--:--"
        }
        let diff = max(0, Int(tomorrow.timeIntervalSince(now)))
        return String(format: "%02d:%02d:%02d", diff / 3600, (diff % 3600) / 60, diff % 60)
    }
}

#Preview {
    DailyChallengeView()
}
