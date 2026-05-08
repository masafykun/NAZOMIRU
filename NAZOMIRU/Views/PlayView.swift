import SwiftUI

struct PlayView: View {
    @Environment(UserStore.self) private var store
    @State private var selectedPuzzle: Puzzle?
    @State private var showPremiumSheet = false
    @State private var navigateToDaily = false

    private let puzzles = Puzzle.samples
    private let dailyPuzzle = Puzzle.dailyChallengeSample

    var body: some View {
        NavigationStack {
            List {
                dailySection
                normalSection
            }
            .listStyle(.insetGrouped)
            .navigationTitle("ナゾを解く")
            .navigationDestination(item: $selectedPuzzle) { puzzle in
                GameView(puzzle: puzzle)
            }
            .navigationDestination(isPresented: $navigateToDaily) {
                GameView(puzzle: dailyPuzzle)
            }
            .sheet(isPresented: $showPremiumSheet) {
                PremiumUpgradeView()
            }
        }
    }

    // MARK: - Daily Challenge Section

    @ViewBuilder
    private var dailySection: some View {
        Section("デイリーチャレンジ") {
            if store.isPuzzleSolved(dailyPuzzle) {
                DailyCompletedRow()
            } else if store.profile.canPlayDailyChallenge {
                DailyActiveRow(puzzle: dailyPuzzle) {
                    store.recordDailyChallengePlay()
                    navigateToDaily = true
                }
            } else {
                LockedPlayRow(message: "本日のデイリーはクリア済み") {
                    showPremiumSheet = true
                }
            }
        }
    }

    // MARK: - Normal Puzzles Section

    @ViewBuilder
    private var normalSection: some View {
        Section("通常問題") {
            ForEach(puzzles) { puzzle in
                PuzzleRowView(puzzle: puzzle, isSolved: store.isPuzzleSolved(puzzle))
                    .contentShape(Rectangle())
                    .onTapGesture { handleTap(puzzle: puzzle) }
            }

            if !store.profile.canPlayNormal && !store.profile.isPremium {
                PlayLimitReachedRow { showPremiumSheet = true }
            }
        }
    }

    private func handleTap(puzzle: Puzzle) {
        if store.isPuzzleSolved(puzzle) {
            // クリア済みは何度でも無料で再プレイ可能
            selectedPuzzle = puzzle
        } else if store.profile.canPlayNormal {
            store.recordNormalPlay()
            selectedPuzzle = puzzle
        } else {
            showPremiumSheet = true
        }
    }
}

// MARK: - Sub-Views

private struct DailyActiveRow: View {
    let puzzle: Puzzle
    let onPlay: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("今日の問題", systemImage: "calendar.badge.clock")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.orange)
                Spacer()
                DifficultyBadge(difficulty: puzzle.difficulty)
            }
            Text(puzzle.question)
                .font(.body)
                .lineLimit(3)
            Button(action: onPlay) {
                Label("挑戦する", systemImage: "play.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
        }
        .padding(.vertical, 4)
    }
}

private struct DailyCompletedRow: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(.green)
            VStack(alignment: .leading, spacing: 2) {
                Text("本日分クリア済み！")
                    .font(.subheadline.weight(.semibold))
                Text("また明日のナゾをお楽しみに")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

private struct LockedPlayRow: View {
    let message: String
    let onUpgrade: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "lock.fill")
                .font(.title3)
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Button("プレミアムで無制限に遊ぶ", action: onUpgrade)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.orange)
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

private struct PlayLimitReachedRow: View {
    let onUpgrade: () -> Void

    var body: some View {
        Button(action: onUpgrade) {
            HStack(spacing: 12) {
                Image(systemName: "crown.fill")
                    .font(.title3)
                    .foregroundStyle(.orange)
                VStack(alignment: .leading, spacing: 2) {
                    Text("本日の無料プレイ回数に達しました")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text("プレミアムプランで無制限にプレイ")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 4)
        }
    }
}

#Preview {
    PlayView()
        .environment(UserStore())
}
