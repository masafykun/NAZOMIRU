import SwiftUI

@Observable
final class GameViewModel {
    var puzzle: Puzzle
    var questionLog: [QuestionEntry] = []
    var inputText: String = ""
    var isThinking: Bool = false
    var showResult: Bool = false
    var showAnswerConfirmation: Bool = false

    private let aiService: any AIServiceProtocol

    init(puzzle: Puzzle, aiService: any AIServiceProtocol = MockAIService()) {
        self.puzzle = puzzle
        self.aiService = aiService
    }

    func submitQuestion() {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isThinking else { return }

        inputText = ""
        isThinking = true

        let pending = QuestionEntry(question: trimmed, answer: .thinking)
        questionLog.append(pending)

        Task {
            do {
                let answer = try await aiService.judge(question: trimmed, puzzle: puzzle)
                replace(pending, with: answer)
            } catch {
                replace(pending, with: .irrelevant)
            }
            isThinking = false
        }
    }

    func declareAnswer() {
        puzzle.isCleared = true
        showResult = true
    }

    private func replace(_ entry: QuestionEntry, with answer: AnswerType) {
        guard let index = questionLog.firstIndex(where: { $0.id == entry.id }) else { return }
        questionLog[index] = QuestionEntry(id: entry.id, question: entry.question, answer: answer)
    }
}
