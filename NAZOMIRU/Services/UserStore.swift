import SwiftUI

@Observable
final class UserStore {
    var profile: UserProfile
    var userMysteries: [UserMystery]
    var solvedPuzzleIDs: Set<String>

    private static let profileKey = "nzm_profile"
    private static let mysteriesKey = "nzm_mysteries"
    private static let solvedKey = "nzm_solved"

    init() {
        self.profile = Self.loadProfile()
        self.userMysteries = Self.loadMysteries()
        self.solvedPuzzleIDs = Self.loadSolved()
    }

    // MARK: - Game

    @discardableResult
    func recordSolved(puzzle: Puzzle, questionCount: Int) -> Int {
        guard !solvedPuzzleIDs.contains(puzzle.id.uuidString) else { return 0 }
        let points = PointsCalculator.calculate(difficulty: puzzle.difficulty, questionCount: questionCount)
        profile.totalSolved += 1
        profile.totalPoints += points
        solvedPuzzleIDs.insert(puzzle.id.uuidString)
        save()
        return points
    }

    func recordNormalPlay() {
        profile.useNormalPlay()
        save()
    }

    func recordDailyChallengePlay() {
        profile.useDailyChallengePlay()
        save()
    }

    func isPuzzleSolved(_ puzzle: Puzzle) -> Bool {
        solvedPuzzleIDs.contains(puzzle.id.uuidString)
    }

    // MARK: - Mystery

    func submitMystery(_ mystery: UserMystery) {
        var m = mystery
        m.status = .pending
        m.submittedAt = Date()
        userMysteries.append(m)
        profile.submittedMysteries += 1
        save()
    }

    // モック: 承認処理（実際はサーバーから）
    func approveMystery(id: UUID) {
        guard let i = userMysteries.firstIndex(where: { $0.id == id }) else { return }
        userMysteries[i].status = .approved
        userMysteries[i].pointsAwarded = UserMystery.approvalPoints
        profile.totalPoints += UserMystery.approvalPoints
        profile.approvedMysteries += 1
        save()
    }

    // MARK: - Profile

    func updateUsername(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        profile.username = trimmed
        save()
    }

    // MARK: - Premium

    func upgradeToPremium() {
        profile.isPremium = true
        save()
    }

    // MARK: - Persistence

    private func save() {
        if let d = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(d, forKey: Self.profileKey)
        }
        if let d = try? JSONEncoder().encode(userMysteries) {
            UserDefaults.standard.set(d, forKey: Self.mysteriesKey)
        }
        UserDefaults.standard.set(Array(solvedPuzzleIDs), forKey: Self.solvedKey)
    }

    private static func loadProfile() -> UserProfile {
        guard let d = UserDefaults.standard.data(forKey: profileKey),
              let v = try? JSONDecoder().decode(UserProfile.self, from: d) else { return UserProfile() }
        return v
    }

    private static func loadMysteries() -> [UserMystery] {
        guard let d = UserDefaults.standard.data(forKey: mysteriesKey),
              let v = try? JSONDecoder().decode([UserMystery].self, from: d) else { return [] }
        return v
    }

    private static func loadSolved() -> Set<String> {
        Set(UserDefaults.standard.stringArray(forKey: solvedKey) ?? [])
    }
}
