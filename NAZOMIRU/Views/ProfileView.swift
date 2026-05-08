import SwiftUI

struct ProfileView: View {
    @Environment(UserStore.self) private var store
    @State private var showPremiumSheet = false
    @State private var showEditUsername = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    avatarSection
                    statsGrid
                    if !store.profile.isPremium {
                        premiumBanner
                    }
                    if !store.userMysteries.isEmpty {
                        myMysteriesSection
                    }
                }
                .padding()
            }
            .navigationTitle("マイページ")
            .sheet(isPresented: $showPremiumSheet) {
                PremiumUpgradeView()
            }
            .sheet(isPresented: $showEditUsername) {
                EditUsernameView()
            }
        }
    }

    private var avatarSection: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(colors: [.orange, .red],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 84, height: 84)
                Image(systemName: "person.fill")
                    .font(.system(size: 38))
                    .foregroundStyle(.white)
            }
            // ユーザー名 + 編集ボタン
            Button {
                showEditUsername = true
            } label: {
                HStack(spacing: 4) {
                    Text(store.profile.username)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.primary)
                    Image(systemName: "pencil")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            Text(store.profile.rankTitle)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(rankColor.opacity(0.15))
                .foregroundStyle(rankColor)
                .clipShape(Capsule())
            if store.profile.isPremium {
                Label("プレミアム会員", systemImage: "crown.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.orange)
            }
        }
    }

    private var statsGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
            spacing: 12
        ) {
            StatCard(
                value: "\(store.profile.totalSolved)",
                label: "解いた問題",
                icon: "checkmark.seal.fill",
                color: .green
            )
            StatCard(
                value: "\(store.profile.totalPoints)",
                label: "ポイント",
                icon: "star.fill",
                color: .yellow
            )
            StatCard(
                value: "\(store.profile.submittedMysteries)",
                label: "投稿したナゾ",
                icon: "pencil.and.list.clipboard",
                color: .blue
            )
        }
    }

    private var premiumBanner: some View {
        Button { showPremiumSheet = true } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Label("プレミアムプラン", systemImage: "crown.fill")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("毎日無制限にプレイ＋全問題解放")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.9))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding()
            .background(
                LinearGradient(colors: [.orange, .pink],
                               startPoint: .leading, endPoint: .trailing)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    private var myMysteriesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("投稿したナゾ")
                .font(.headline)
            ForEach(store.userMysteries) { mystery in
                MysteryStatusRow(mystery: mystery)
            }
        }
    }

    private var rankColor: Color {
        switch store.profile.totalPoints {
        case ..<100: .gray
        case 100..<500: .blue
        case 500..<1500: .green
        case 1500..<5000: .orange
        default: .purple
        }
    }
}

private struct StatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.title2.bold())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct MysteryStatusRow: View {
    let mystery: UserMystery

    private var statusColor: Color {
        switch mystery.status {
        case .draft: .secondary
        case .pending: .orange
        case .approved: .green
        case .rejected: .red
        }
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(mystery.title)
                    .font(.subheadline.weight(.medium))
                if mystery.status == .approved {
                    Text("+\(mystery.pointsAwarded) pt")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }
            Spacer()
            Text(mystery.status.rawValue)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(statusColor.opacity(0.15))
                .foregroundStyle(statusColor)
                .clipShape(Capsule())
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - ユーザー名編集シート

struct EditUsernameView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(UserStore.self) private var store
    @State private var draft = ""

    private var isValid: Bool {
        let t = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        return !t.isEmpty && t.count <= 20
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("ユーザー名", text: $draft)
                        .autocorrectionDisabled()
                } footer: {
                    Text("\(draft.count) / 20文字")
                        .foregroundStyle(draft.count > 20 ? .red : .secondary)
                }
            }
            .navigationTitle("ユーザー名を変更")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        store.updateUsername(draft)
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
        .onAppear {
            draft = store.profile.username
        }
        .presentationDetents([.height(200)])
    }
}

#Preview {
    ProfileView()
        .environment(UserStore())
}
