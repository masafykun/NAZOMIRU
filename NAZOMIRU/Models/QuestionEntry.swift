import Foundation

enum AnswerType: String {
    case yes = "はい"
    case no = "いいえ"
    case irrelevant = "関係ありません"
    case thinking = "考え中..."
}

struct QuestionEntry: Identifiable {
    let id: UUID
    let question: String
    let answer: AnswerType

    init(id: UUID = UUID(), question: String, answer: AnswerType) {
        self.id = id
        self.question = question
        self.answer = answer
    }
}
