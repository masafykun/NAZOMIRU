import Foundation

enum MysterySubmissionStatus: String, Codable {
    case draft = "下書き"
    case pending = "審査中"
    case approved = "承認済み"
    case rejected = "却下"
}

struct UserMystery: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var question: String
    var answer: String
    var explanation: String
    var difficulty: Difficulty
    var status: MysterySubmissionStatus = .draft
    var submittedAt: Date?
    var pointsAwarded: Int = 0

    static let approvalPoints = 500
}
