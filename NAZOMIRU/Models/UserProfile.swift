import Foundation

struct UserProfile: Codable {
    var username: String = "探偵"
    var totalSolved: Int = 0
    var totalPoints: Int = 0
    var submittedMysteries: Int = 0
    var approvedMysteries: Int = 0
    var isPremium: Bool = false

    // 通常問題の1日プレイ制限
    var lastNormalPlayDate: Date = .distantPast
    var normalPlaysToday: Int = 0
    static let freeNormalPlaysPerDay = 1

    // デイリーチャレンジの1日制限
    var lastDailyChallengeDate: Date = .distantPast

    var canPlayNormal: Bool {
        if isPremium { return true }
        if !Calendar.current.isDateInToday(lastNormalPlayDate) { return true }
        return normalPlaysToday < Self.freeNormalPlaysPerDay
    }

    var canPlayDailyChallenge: Bool {
        if isPremium { return true }
        return !Calendar.current.isDateInToday(lastDailyChallengeDate)
    }

    var rankTitle: String {
        switch totalPoints {
        case ..<100: "ビギナー"
        case 100..<500: "探偵見習い"
        case 500..<1500: "探偵"
        case 1500..<5000: "名探偵"
        default: "伝説の探偵"
        }
    }

    mutating func useNormalPlay() {
        if !Calendar.current.isDateInToday(lastNormalPlayDate) {
            normalPlaysToday = 0
        }
        normalPlaysToday += 1
        lastNormalPlayDate = Date()
    }

    mutating func useDailyChallengePlay() {
        lastDailyChallengeDate = Date()
    }
}
