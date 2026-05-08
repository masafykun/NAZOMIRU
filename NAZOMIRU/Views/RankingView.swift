import SwiftUI

struct RankingView: View {
    @Environment(UserStore.self) private var store
    @State private var rankingType: RankingType = .points

    enum RankingType: String, CaseIterable {
        case points = "ポイント"
        case solved = "解いた数"
    }

    private var ranked: [(rank: Int, player: PlayerEntry)] {
        var players = PlayerEntry.mockPlayers
        players.append(PlayerEntry(
            name: "あなた",
            points: store.profile.totalPoints,
            solved: store.profile.totalSolved,
            isPremium: store.profile.isPremium,
            isCurrentUser: true
        ))
        let sorted = rankingType == .points
            ? players.sorted { $0.points > $1.points }
            : players.sorted { $0.solved > $1.solved }
        return sorted.enumerated().map { ($0 + 1, $1) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("種別", selection: $rankingType) {
                    ForEach(RankingType.allCases, id: \.self) { Text($0.rawValue) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 10)

                ScrollView {
                    LazyVStack(spacing: 0, pinnedViews: []) {
                        // 表彰台
                        if ranked.count >= 3 {
                            PodiumView(
                                first: ranked[0].player,
                                second: ranked[1].player,
                                third: ranked[2].player,
                                rankingType: rankingType
                            )
                            .padding(.vertical, 8)
                        }

                        // 4位以降
                        VStack(spacing: 0) {
                            ForEach(ranked.dropFirst(3), id: \.player.id) { rank, player in
                                RankingRow(rank: rank, player: player, rankingType: rankingType)
                                if rank != ranked.last?.rank {
                                    Divider().padding(.leading, 56)
                                }
                            }
                        }
                        .background(Color(.systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .padding(.horizontal)
                        .padding(.bottom, 16)

                        // 自分の順位（ランク外の場合）
                        if let myEntry = ranked.first(where: { $0.player.isCurrentUser }),
                           myEntry.rank > 10 {
                            currentUserBanner(rank: myEntry.rank, player: myEntry.player)
                                .padding(.horizontal)
                                .padding(.bottom, 16)
                        }
                    }
                }
            }
            .navigationTitle("ランキング")
            .background(Color(.systemGroupedBackground))
        }
    }

    private func currentUserBanner(rank: Int, player: PlayerEntry) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "person.circle.fill")
                .font(.title2)
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 2) {
                Text("あなたの順位")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(rank)位")
                    .font(.headline)
            }
            Spacer()
            Text(rankingType == .points ? "\(player.points) pt" : "\(player.solved)問")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.orange)
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color.orange.opacity(0.4), lineWidth: 1)
        )
    }
}

// MARK: - 表彰台

private struct PodiumView: View {
    let first: PlayerEntry
    let second: PlayerEntry
    let third: PlayerEntry
    let rankingType: RankingView.RankingType

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            // 2位
            PodiumColumn(rank: 2, player: second, height: 80, color: .gray, rankingType: rankingType)
            // 1位
            PodiumColumn(rank: 1, player: first, height: 110, color: .yellow, rankingType: rankingType)
            // 3位
            PodiumColumn(rank: 3, player: third, height: 60, color: .orange, rankingType: rankingType)
        }
        .padding(.horizontal, 16)
    }
}

private struct PodiumColumn: View {
    let rank: Int
    let player: PlayerEntry
    let height: CGFloat
    let color: Color
    let rankingType: RankingView.RankingType

    private var medalIcon: String {
        switch rank {
        case 1: "trophy.fill"
        case 2: "medal.fill"
        default: "medal.fill"
        }
    }

    var body: some View {
        VStack(spacing: 6) {
            // アバター + 名前
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 44, height: 44)
                    Image(systemName: "person.fill")
                        .font(.title3)
                        .foregroundStyle(color)
                }
                .overlay(alignment: .topTrailing) {
                    if player.isPremium {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(.orange)
                            .offset(x: 2, y: -2)
                    }
                }

                Text(player.name)
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
                    .frame(maxWidth: 80)

                Text(rankingType == .points ? "\(player.points)pt" : "\(player.solved)問")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            // 台座
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(color.opacity(0.5), lineWidth: 1.5)
                    )
                VStack(spacing: 2) {
                    Image(systemName: rank == 1 ? "trophy.fill" : "medal.fill")
                        .font(.title3)
                        .foregroundStyle(color)
                    Text("\(rank)位")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(color)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 4位以降の行

private struct RankingRow: View {
    let rank: Int
    let player: PlayerEntry
    let rankingType: RankingView.RankingType

    var body: some View {
        HStack(spacing: 12) {
            // 順位
            Text("\(rank)")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.secondary)
                .frame(width: 28, alignment: .center)

            // アバター
            ZStack {
                Circle()
                    .fill(player.isCurrentUser ? Color.orange.opacity(0.15) : Color(.systemGray5))
                    .frame(width: 36, height: 36)
                Image(systemName: "person.fill")
                    .font(.subheadline)
                    .foregroundStyle(player.isCurrentUser ? .orange : .secondary)
            }

            // 名前
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(player.name)
                        .font(.subheadline.weight(player.isCurrentUser ? .semibold : .regular))
                    if player.isPremium {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(.orange)
                    }
                    if player.isCurrentUser {
                        Text("YOU")
                            .font(.system(size: 9, weight: .bold))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(Color.orange)
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    }
                }
                Text(rankingType == .points
                     ? "\(player.solved)問クリア"
                     : "\(player.points) pt")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(rankingType == .points ? "\(player.points) pt" : "\(player.solved)問")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(player.isCurrentUser ? .orange : .primary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(player.isCurrentUser ? Color.orange.opacity(0.05) : Color.clear)
    }
}

// MARK: - データモデル

struct PlayerEntry: Identifiable {
    let id = UUID()
    let name: String
    let points: Int
    let solved: Int
    let isPremium: Bool
    var isCurrentUser: Bool = false

    static let mockPlayers: [PlayerEntry] = [
        PlayerEntry(name: "名探偵コード", points: 4820, solved: 28, isPremium: true),
        PlayerEntry(name: "ミステリーハンター", points: 3210, solved: 19, isPremium: true),
        PlayerEntry(name: "謎解き職人", points: 2780, solved: 15, isPremium: false),
        PlayerEntry(name: "推理王者", points: 2150, solved: 13, isPremium: true),
        PlayerEntry(name: "シャーロック", points: 1830, solved: 11, isPremium: false),
        PlayerEntry(name: "ワトソン博士", points: 1450, solved: 9, isPremium: true),
        PlayerEntry(name: "探偵の卵", points: 980, solved: 7, isPremium: false),
        PlayerEntry(name: "謎ビギナー", points: 420, solved: 4, isPremium: false),
    ]
}

#Preview {
    RankingView()
        .environment(UserStore())
}
