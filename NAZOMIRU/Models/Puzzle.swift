import Foundation

enum Difficulty: String, CaseIterable, Codable {
    case easy = "初級"
    case medium = "中級"
    case hard = "上級"
}

struct Puzzle: Identifiable, Hashable {
    let id: UUID
    let title: String
    let question: String
    let answer: String
    let explanation: String
    let difficulty: Difficulty
    let keywords: [String]
    var isCleared: Bool

    init(
        id: UUID = UUID(),
        title: String,
        question: String,
        answer: String,
        explanation: String,
        difficulty: Difficulty,
        keywords: [String] = [],
        isCleared: Bool = false
    ) {
        self.id = id
        self.title = title
        self.question = question
        self.answer = answer
        self.explanation = explanation
        self.difficulty = difficulty
        self.keywords = keywords
        self.isCleared = isCleared
    }
}

extension Puzzle {
    static let samples: [Puzzle] = [
        Puzzle(
            id: UUID(uuidString: "00000001-0000-0000-0000-000000000001")!,
            title: "海辺のレストラン",
            question: "ある男がレストランで「ウミガメのスープ」を注文した。一口飲んで料金を払い、家に帰った後、自殺した。なぜ？",
            answer: "男はかつて遭難し、仲間が作った「ウミガメのスープ」を飲んで生き延びた。しかし本物のスープを飲んで、あのスープが本物ではなかったと気づいた。仲間の肉で作られたスープだったのだ。",
            explanation: "水平思考パズルの古典的名問。漂流中に飲んだスープの正体が人肉だったことに、本物のウミガメのスープを飲んで初めて気づいたのが真相。",
            difficulty: .hard,
            keywords: ["漂流", "遭難", "仲間", "肉", "本物", "偽物", "人肉"]
        ),
        Puzzle(
            id: UUID(uuidString: "00000001-0000-0000-0000-000000000002")!,
            title: "エレベーターの謎",
            question: "ある男は毎朝エレベーターで1階から7階まで乗るが、帰りは10階からエレベーターで1階まで乗る。なぜ？",
            answer: "その男は背が低く、7階より上のボタンに手が届かない。朝は7階のボタンを自分で押せるが、帰りは10階以上のボタンに届かないため10階止まりになる。雨の日は傘でボタンを押せるので最上階まで行ける。",
            explanation: "視点の転換が重要な問題。身体的な制約という意外な盲点に気づくことがカギ。",
            difficulty: .easy,
            keywords: ["背", "低い", "ボタン", "届かない", "傘", "身長", "小さい"]
        ),
        Puzzle(
            id: UUID(uuidString: "00000001-0000-0000-0000-000000000003")!,
            title: "密室の男",
            question: "男が密室の中で死んでいた。部屋の中には縄と椅子だけがあった。縄は天井から吊るされていたが、椅子は離れた場所にあった。どうやって死んだ？",
            answer: "男は氷の台に乗って首を吊り、氷が溶けて椅子のように見えた痕跡が残った。椅子は関係なく、最初から氷の上に立っていたのだ。",
            explanation: "密室トリックの応用問題。目に見えないもの（溶けた氷）を想像する力が問われる。",
            difficulty: .medium,
            keywords: ["氷", "溶ける", "台", "首吊り", "水", "溶けた"]
        )
    ]

    static let dailyChallengeSample = Puzzle(
        id: UUID(uuidString: "00000001-0000-0000-0000-000000000099")!,
        title: "本日のデイリーチャレンジ",
        question: "ある女性が雨の日に外出した。傘も帽子も持たず、雨宿りもしなかったが、髪の毛は一本も濡れなかった。なぜ？",
        answer: "その女性は禿げていて、髪の毛が一本もなかった。",
        explanation: "シンプルながら盲点をつく問題。「髪が濡れなかった」という条件に、そもそも髪がないという可能性を見落としがち。",
        difficulty: .easy,
        keywords: ["禿げ", "はげ", "髪がない", "頭", "坊主", "薄毛"]
    )
}
