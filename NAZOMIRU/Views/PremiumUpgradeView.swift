import SwiftUI

struct PremiumUpgradeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(UserStore.self) private var store
    @State private var isPurchasing = false

    private let features: [(icon: String, text: String, color: Color)] = [
        ("infinity", "通常問題を毎日無制限にプレイ", .blue),
        ("calendar.badge.clock", "デイリーチャレンジを何度でも", .orange),
        ("bolt.fill", "全問題を即開放", .yellow),
        ("star.fill", "限定バッジ「プレミアム探偵」", .purple)
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // ヘッダー
                VStack(spacing: 12) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.orange)
                    Text("プレミアムプラン")
                        .font(.largeTitle.bold())
                    Text("ナゾミルをもっと楽しもう")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 32)
                .padding(.bottom, 28)

                // 特典リスト
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(features, id: \.text) { feature in
                        FeatureRow(icon: feature.icon, text: feature.text, color: feature.color)
                    }
                }
                .padding(.horizontal, 24)

                Spacer()

                // 価格・購入ボタン
                VStack(spacing: 12) {
                    Text("¥480 / 月")
                        .font(.title2.bold())
                    Text("いつでもキャンセル可能")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Button(action: purchase) {
                        Group {
                            if isPurchasing {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("プレミアムにアップグレード")
                                    .font(.headline)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .disabled(isPurchasing || store.profile.isPremium)

                    if store.profile.isPremium {
                        Label("プレミアム会員です", systemImage: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(.green)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
            .navigationTitle("プレミアム")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }

    private func purchase() {
        isPurchasing = true
        // TODO: StoreKit 2で実際の課金処理を実装
        Task {
            try? await Task.sleep(for: .seconds(1))
            store.upgradeToPremium()
            isPurchasing = false
            dismiss()
        }
    }
}

private struct FeatureRow: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 28)
            Text(text)
                .font(.body)
        }
    }
}

#Preview {
    PremiumUpgradeView()
        .environment(UserStore())
}
