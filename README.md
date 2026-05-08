# 🔍 NAZOMIRU（ナゾミル）

> AIと一緒に解く、水平思考パズルアプリ。

謎のシナリオに対して「はい / いいえ / 関係ありません」で答えられる質問を繰り返し、真相を導き出す水平思考パズル（ウミガメのスープ）iOSアプリです。

![Swift](https://img.shields.io/badge/Swift-5.9+-FA7343?style=flat-square&logo=swift)
![Xcode](https://img.shields.io/badge/Xcode-15+-147EFB?style=flat-square&logo=xcode)
![iOS](https://img.shields.io/badge/iOS-17+-000000?style=flat-square&logo=apple)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square)

---

## 📸 スクリーンショット

| マイページ | ナゾを解く | ゲーム中 | 正解！ |
|---|---|---|---|
| ![profile](screenshots/profile.png) | ![play](screenshots/play.png) | ![game](screenshots/game.png) | ![result](screenshots/result.png) |

---

## ✨ 特徴

- **水平思考パズル** — 古典的なウミガメのスープ問題を収録
- **AI判定** — 質問に対して「はい / いいえ / 関係ありません」をAIが判定
- **デイリーチャレンジ** — 毎日新しい問題に挑戦
- **ポイント＆ランク** — 少ない質問数でクリアするほど高得点
- **ナゾを投稿** — 自分でオリジナルの謎を作成・投稿できる
- **プレミアム対応** — 無制限プレイ・全問題解放

---

## 🛠️ 技術スタック

| カテゴリ | 技術 |
|---|---|
| 言語 | Swift 5.9+ |
| UI フレームワーク | SwiftUI |
| 状態管理 | `@Observable` / `@Environment` |
| データ永続化 | UserDefaults |
| AIサービス | モック実装（将来的にLLM API連携予定） |
| 最低対応 OS | iOS 17+ |

---

## 📁 ディレクトリ構成

```
NAZOMIRU/
├── NAZOMIRU/
│   ├── NAZOMIRUApp.swift          # エントリポイント
│   ├── ContentView.swift          # タブナビゲーション
│   ├── Models/
│   │   ├── Puzzle.swift           # パズルデータモデル・サンプル問題
│   │   ├── QuestionEntry.swift    # 質問ログエントリ
│   │   ├── UserMystery.swift      # ユーザー投稿謎モデル
│   │   └── UserProfile.swift      # ユーザープロフィール・ランク
│   ├── Views/
│   │   ├── PlayView.swift         # パズル一覧・デイリーチャレンジ
│   │   ├── GameView.swift         # ゲーム画面（質問 ↔ AI応答）
│   │   ├── ResultView.swift       # 正解演出・解説表示
│   │   ├── ProfileView.swift      # マイページ・統計
│   │   ├── RankingView.swift      # ランキング画面
│   │   ├── CreateMysteryView.swift # ナゾ投稿フォーム
│   │   ├── DailyChallengeView.swift
│   │   └── PremiumUpgradeView.swift
│   ├── ViewModels/
│   │   └── GameViewModel.swift    # ゲームロジック・AI呼び出し
│   └── Services/
│       ├── AIService.swift        # AI判定プロトコル・モック実装
│       ├── UserStore.swift        # ユーザーデータ管理
│       └── PointsCalculator.swift # ポイント計算ロジック
├── NAZOMIRU.xcodeproj/
├── screenshots/
└── .gitignore
```

---

## 🎮 ゲームの流れ

1. **問題を選ぶ** — デイリーチャレンジまたは通常問題から選択
2. **質問する** — 「〇〇は関係ありますか？」などと入力
3. **AI判定** — はい / いいえ / 関係ありません で回答
4. **正解を宣言** — 真相に辿り着いたら「正解を宣言する」
5. **解説を見る** — 真相と解説、獲得ポイントを表示

---

## 🚀 セットアップ

```bash
# 1. リポジトリをクローン
git clone https://github.com/masafykun/NAZOMIRU.git
cd NAZOMIRU

# 2. Xcode で開く
open NAZOMIRU.xcodeproj
```

> AIサービスは現在モック実装です。本番APIへの接続は `AIService.swift` の `AIServiceProtocol` を実装してください。

---

## ライセンス

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square)](https://opensource.org/licenses/MIT)

このプロジェクトは **MIT ライセンス** のもとで公開しています。

© 2026 masafykun (https://github.com/masafykun)
