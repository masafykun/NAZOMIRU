import SwiftUI

struct ResultView: View {
    let puzzle: Puzzle
    let pointsEarned: Int
    let questionCount: Int
    @Environment(\.dismiss) private var dismiss
    @State private var bouncing = false
    @State private var showExplanation = false

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                // 正解演出
                VStack(spacing: 12) {
                    Text("🎉")
                        .font(.system(size: 80))
                        .scaleEffect(bouncing ? 1.2 : 1.0)
                        .animation(
                            .spring(response: 0.3, dampingFraction: 0.4).repeatCount(4, autoreverses: true),
                            value: bouncing
                        )
                    Text("正解！")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.orange)
                    Text(puzzle.title)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 60)

                // ポイント表示
                if showExplanation {
                    pointsBadge
                        .transition(.scale.combined(with: .opacity))
                }

                // 解説
                if showExplanation {
                    VStack(alignment: .leading, spacing: 20) {
                        ExplanationCard(
                            title: "真相",
                            content: puzzle.answer,
                            icon: "key.fill",
                            color: .orange
                        )
                        ExplanationCard(
                            title: "解説",
                            content: puzzle.explanation,
                            icon: "text.bubble.fill",
                            color: .blue
                        )
                    }
                    .padding(.horizontal)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                Button("問題一覧に戻る") { dismiss() }
                    .buttonStyle(.borderedProminent)
                    .padding(.horizontal)
                    .padding(.bottom, 32)
            }
        }
        .onAppear {
            bouncing = true
            withAnimation(.easeOut.delay(0.5)) {
                showExplanation = true
            }
        }
    }

    private var pointsBadge: some View {
        VStack(spacing: 6) {
            if pointsEarned > 0 {
                HStack(spacing: 6) {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                    Text("+\(pointsEarned) pt")
                        .font(.title2.bold())
                        .foregroundStyle(.orange)
                }
                Text(PointsCalculator.bonusLabel(questionCount: questionCount))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("クリア済みの問題です")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
    }
}

private struct ExplanationCard: View {
    let title: String
    let content: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(color)
            Text(content)
                .font(.body)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

#Preview {
    ResultView(puzzle: Puzzle.samples[0], pointsEarned: 150, questionCount: 4)
}
