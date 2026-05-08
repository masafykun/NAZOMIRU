import Foundation

enum PointsCalculator {
    static func calculate(difficulty: Difficulty, questionCount: Int) -> Int {
        let base: Int
        switch difficulty {
        case .easy: base = 100
        case .medium: base = 200
        case .hard: base = 400
        }

        let multiplier: Double
        switch questionCount {
        case ..<6: multiplier = 1.5    // ≤5問: ボーナス +50%
        case 6..<11: multiplier = 1.25 // 6〜10問: +25%
        case 11..<21: multiplier = 1.0 // 11〜20問: 標準
        default: multiplier = 0.8      // 21問〜: -20%
        }

        return Int(Double(base) * multiplier)
    }

    static func bonusLabel(questionCount: Int) -> String {
        switch questionCount {
        case ..<6: "天才的！ ×1.5"
        case 6..<11: "少ない問いで解いた ×1.25"
        case 11..<21: "標準クリア"
        default: "問いが多かった… ×0.8"
        }
    }
}
