import Foundation

// 将来的にOpenAI / Gemini APIをサーバー経由で叩く際はこのプロトコルを実装する
protocol AIServiceProtocol {
    func judge(question: String, puzzle: Puzzle) async throws -> AnswerType
}

enum AIServiceError: LocalizedError {
    case networkError
    case invalidResponse
    case rateLimitExceeded

    var errorDescription: String? {
        switch self {
        case .networkError: "ネットワークエラーが発生しました"
        case .invalidResponse: "不正なレスポンスです"
        case .rateLimitExceeded: "リクエストが多すぎます。しばらく待ってください"
        }
    }
}

// 開発用モック実装
final class MockAIService: AIServiceProtocol {
    func judge(question: String, puzzle: Puzzle) async throws -> AnswerType {
        try await Task.sleep(for: .milliseconds(900))

        let normalized = question.lowercased()
        for keyword in puzzle.keywords where normalized.contains(keyword.lowercased()) {
            return .yes
        }

        // キーワード一致なしの場合は確率で返す（いいえ寄り）
        let weightedAnswers: [AnswerType] = [.no, .no, .no, .irrelevant]
        return weightedAnswers.randomElement() ?? .no
    }
}
