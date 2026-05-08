import SwiftUI

struct GameView: View {
    @State private var viewModel: GameViewModel
    @Environment(UserStore.self) private var store
    @FocusState private var isInputFocused: Bool
    @State private var pointsEarned: Int = 0

    init(puzzle: Puzzle) {
        _viewModel = State(wrappedValue: GameViewModel(puzzle: puzzle))
    }

    var body: some View {
        @Bindable var vm = viewModel

        VStack(spacing: 0) {
            PuzzleCardView(puzzle: vm.puzzle)

            Divider()

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 10) {
                        if vm.questionLog.isEmpty {
                            EmptyLogHintView()
                        } else {
                            ForEach(vm.questionLog) { entry in
                                QuestionBubbleView(entry: entry)
                                    .id(entry.id)
                            }
                        }
                    }
                    .padding()
                }
                .onChange(of: vm.questionLog.count) {
                    if let last = vm.questionLog.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
            }

            Divider()

            InputBarView(
                text: $vm.inputText,
                isThinking: vm.isThinking,
                isFocused: $isInputFocused,
                onSubmit: vm.submitQuestion,
                onDeclareAnswer: { vm.showAnswerConfirmation = true }
            )
        }
        .navigationTitle(vm.puzzle.title)
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: vm.showResult) { _, isShowing in
            if isShowing {
                pointsEarned = store.recordSolved(
                    puzzle: vm.puzzle,
                    questionCount: vm.questionLog.count
                )
            }
        }
        .fullScreenCover(isPresented: $vm.showResult) {
            ResultView(puzzle: vm.puzzle, pointsEarned: pointsEarned, questionCount: vm.questionLog.count)
        }
        .confirmationDialog(
            "正解を宣言しますか？",
            isPresented: $vm.showAnswerConfirmation,
            titleVisibility: .visible
        ) {
            Button("正解！解説を見る") { vm.declareAnswer() }
            Button("まだ続ける", role: .cancel) {}
        } message: {
            Text("本当に真相に辿り着きましたか？")
        }
    }
}

private struct PuzzleCardView: View {
    let puzzle: Puzzle

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            DifficultyBadge(difficulty: puzzle.difficulty)
            Text(puzzle.question)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
    }
}

private struct EmptyLogHintView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "questionmark.bubble")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("「はい / いいえ / 関係ありません」\nで答えられる質問をしてみよう")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 48)
    }
}

private struct QuestionBubbleView: View {
    let entry: QuestionEntry

    private var answerColor: Color {
        switch entry.answer {
        case .yes: .green
        case .no: .red
        case .irrelevant: .secondary
        case .thinking: .blue
        }
    }

    private var answerIcon: String {
        switch entry.answer {
        case .yes: "checkmark.circle.fill"
        case .no: "xmark.circle.fill"
        case .irrelevant: "minus.circle.fill"
        case .thinking: "ellipsis.circle.fill"
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(entry.question)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.accentColor)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .frame(maxWidth: .infinity, alignment: .trailing)

            VStack(spacing: 2) {
                Image(systemName: answerIcon)
                    .font(.title3)
                    .foregroundStyle(answerColor)
                Text(entry.answer.rawValue)
                    .font(.caption2)
                    .foregroundStyle(answerColor)
                    .multilineTextAlignment(.center)
            }
            .frame(width: 70)
        }
    }
}

private struct InputBarView: View {
    @Binding var text: String
    let isThinking: Bool
    var isFocused: FocusState<Bool>.Binding
    let onSubmit: () -> Void
    let onDeclareAnswer: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                TextField("質問を入力...", text: $text, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .focused(isFocused)
                    .lineLimit(1...4)
                    .disabled(isThinking)
                    .onSubmit { onSubmit() }

                Button(action: onSubmit) {
                    Group {
                        if isThinking {
                            ProgressView().frame(width: 20, height: 20)
                        } else {
                            Image(systemName: "paperplane.fill")
                        }
                    }
                    .frame(width: 36, height: 36)
                }
                .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isThinking)
                .buttonStyle(.borderedProminent)
            }

            Button(action: onDeclareAnswer) {
                Label("正解を宣言する", systemImage: "flag.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(.orange)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}

#Preview {
    NavigationStack {
        GameView(puzzle: Puzzle.samples[0])
    }
    .environment(UserStore())
}
