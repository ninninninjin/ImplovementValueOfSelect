# ImplovementValueOfSelect

## プロジェクト概要
飲食選択の記録を蓄積し、「選択する自分」を育てるiPhoneアプリ。
結果の良し悪しを評価するのではなく、選び方のパターンを可視化する。

詳細は `docs/requirements.md` を参照。

## 設計思想（ブレない原則）
- 選択を楽にすることが目的ではない
- 正解・レコメンドを提示しない
- 結果ではなく「選び方」に価値を置く

## 技術スタック
- プラットフォーム: iOS 17以上
- 言語: Swift 5.9+
- UI: SwiftUI + @Observable（MVVM）
- バックエンド: Supabase（Auth / PostgreSQL / Storage / Realtime）
- 地図・住所補完: MapKit（MKLocalSearch）
- 依存管理: Swift Package Manager
- 外部パッケージ: supabase-swift

## よく使うコマンド
- ビルド: `xcodebuild -scheme ImplovementValueOfSelect -destination 'platform=iOS Simulator,name=iPhone 16'`
- テスト: `xcodebuild test -scheme ImplovementValueOfSelect`

## 現在の開発状況
- [x] 要件定義（docs/requirements.md）
- [x] 画面設計（docs/screen-design.md）
- [x] 技術構成・基本設計（docs/technical-design.md）
- [x] テスト設計（docs/test-design.md）
- [ ] Xcodeプロジェクト作成（要Mac・Xcode）
- [ ] Core層実装（SupabaseClient・モデル・Repository）
- [ ] 認証画面実装
- [ ] 記録入力フロー実装
- [ ] ホーム・詳細画面実装
- [ ] マップ画面実装
- [ ] 分析画面実装
- [ ] フレンド画面実装
- [ ] プロフィール画面実装

## 注意事項
- MapAPI（住所自動補完）は外部依存。APIキーは環境変数で管理すること
- フレンドへの共有は「日時・店名・写真のみ」。満足度・感想・タグは絶対に含めない
