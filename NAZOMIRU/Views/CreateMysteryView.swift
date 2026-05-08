import SwiftUI

struct CreateMysteryView: View {
    @Environment(UserStore.self) private var store
    @State private var title = ""
    @State private var question = ""
    @State private var answer = ""
    @State private var explanation = ""
    @State private var difficulty: Difficulty = .easy
    @State private var showConfirmation = false
    @State private var showSuccess = false

    private var isFormValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !explanation.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("基本情報") {
                    TextField("タイトル（例: 海辺のレストラン）", text: $title)
                    Picker("難易度", selection: $difficulty) {
                        ForEach(Difficulty.allCases, id: \.self) { d in
                            Text(d.rawValue).tag(d)
                        }
                    }
                }

                Section {
                    TextEditor(text: $question)
                        .frame(minHeight: 80)
                } header: {
                    Text("問題文")
                } footer: {
                    Text("「はい/いいえ/関係ありません」で答えられる問題を作ってください")
                        .font(.caption)
                }

                Section {
                    TextEditor(text: $answer)
                        .frame(minHeight: 60)
                } header: {
                    Text("答え（真相）")
                }

                Section {
                    TextEditor(text: $explanation)
                        .frame(minHeight: 80)
                } header: {
                    Text("解説")
                } footer: {
                    Text("なぜその答えになるのか、背景を丁寧に説明してください")
                        .font(.caption)
                }

                Section {
                    pointsInfoRow
                }
            }
            .navigationTitle("ナゾを投稿")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("投稿") { showConfirmation = true }
                        .disabled(!isFormValid)
                }
            }
            .confirmationDialog("ナゾを投稿しますか？", isPresented: $showConfirmation, titleVisibility: .visible) {
                Button("投稿する") { submit() }
                Button("キャンセル", role: .cancel) {}
            } message: {
                Text("審査後に承認されると \(UserMystery.approvalPoints) ptが付与されます")
            }
            .alert("投稿しました！", isPresented: $showSuccess) {
                Button("OK") { resetForm() }
            } message: {
                Text("審査結果はマイページで確認できます")
            }
        }
    }

    private var pointsInfoRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "star.fill")
                .foregroundStyle(.yellow)
            VStack(alignment: .leading, spacing: 2) {
                Text("投稿ボーナス")
                    .font(.subheadline.weight(.semibold))
                Text("承認されると \(UserMystery.approvalPoints) pt 獲得！")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private func submit() {
        let mystery = UserMystery(
            title: title,
            question: question,
            answer: answer,
            explanation: explanation,
            difficulty: difficulty
        )
        store.submitMystery(mystery)
        showSuccess = true
    }

    private func resetForm() {
        title = ""
        question = ""
        answer = ""
        explanation = ""
        difficulty = .easy
    }
}

#Preview {
    CreateMysteryView()
        .environment(UserStore())
}
