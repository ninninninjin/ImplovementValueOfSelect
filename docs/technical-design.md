# 技術構成・基本設計書
## ImplovementValueOfSelect

最終更新: 2026-05-04

---

## 1. 技術スタック

| レイヤー | 採用技術 | 理由 |
|---|---|---|
| 言語 | Swift 5.9+ | iOS アプリ標準 |
| UI | SwiftUI | 宣言的UIで初心者にも読み書きしやすい |
| アーキテクチャ | MVVM | シンプルで学習コストが低い |
| 状態管理 | @Observable（iOS 17+） | SwiftUI標準。ボイラープレートが少ない |
| 最低iOS | iOS 17以上 | @Observable など最新機能が使える |
| バックエンド | Supabase | 認証・DB・ストレージ一体。PostgreSQLで型が明確 |
| 地図・住所補完 | MapKit | 無料・Apple標準・APIキー不要 |
| 依存管理 | Swift Package Manager | Xcode標準。追加ツール不要 |

### 外部パッケージ（SPM）

| パッケージ | 用途 |
|---|---|
| supabase-swift | Supabase公式iOSクライアント |

---

## 2. システム構成図

```
iPhone アプリ（SwiftUI）
       │
       │ HTTPS
       ▼
  Supabase（BaaS）
  ├── Auth         ← ログイン・ユーザー管理
  ├── PostgreSQL   ← 記録・フレンド関係などのデータ
  ├── Storage      ← 写真ファイル
  └── Realtime     ← フレンドタイムラインの更新通知
       │
       │（住所補完のみ）
       ▼
  MapKit / MKLocalSearch
  └── Apple の地図サービス（無料・APIキー不要）
```

---

## 3. データベース設計（PostgreSQL）

### テーブル一覧

```
users          ユーザー情報
records        選択記録
record_tags    記録に紐づくタグ（中間テーブル）
friendships    フレンド関係
```

---

### `users`（ユーザー）

| カラム | 型 | 説明 |
|---|---|---|
| id | uuid (PK) | Supabase Auth の uid と同一 |
| username | text | ユニークなユーザー名 |
| display_name | text | 表示名 |
| avatar_url | text | プロフィール画像URL（任意） |
| created_at | timestamptz | 作成日時 |

---

### `records`（選択記録）

| カラム | 型 | 説明 |
|---|---|---|
| id | uuid (PK) | |
| user_id | uuid (FK → users) | |
| category | text | 上位ジャンル（例: '飲食'） |
| sub_category | text | 詳細カテゴリ（例: 'ラーメン'） |
| store_name | text | 店名 |
| address | text | 住所（自動補完で取得） |
| latitude | float8 | 緯度（マップ表示用） |
| longitude | float8 | 経度（マップ表示用） |
| satisfaction | int2 | 満足度 1〜5 |
| note | text | 備考（任意） |
| impression | text | 感想（任意） |
| photo_url | text | 写真のStorageパス（任意） |
| qa_answer_1 | text | 解釈Q1の回答（任意） |
| qa_answer_2 | text | 解釈Q2の回答（任意） |
| qa_answer_3 | text | 解釈Q3の回答（任意） |
| visited_at | timestamptz | 体験日時 |
| created_at | timestamptz | 記録作成日時 |

---

### `record_tags`（記録↔タグ 中間テーブル）

| カラム | 型 | 説明 |
|---|---|---|
| id | uuid (PK) | |
| record_id | uuid (FK → records) | |
| tag_name | text | タグ名（'雰囲気で選んだ' など） |

※ タグは10個の固定値 + 自由入力。自由入力の場合はそのままテキストで保存。

---

### `friendships`（フレンド関係）

| カラム | 型 | 説明 |
|---|---|---|
| id | uuid (PK) | |
| requester_id | uuid (FK → users) | 申請した側 |
| addressee_id | uuid (FK → users) | 申請された側 |
| status | text | 'pending' / 'accepted' |
| created_at | timestamptz | |

---

### Row Level Security（RLS）方針

Supabaseでは必ずRLSを有効にする。

| テーブル | 読み取り | 書き込み |
|---|---|---|
| users | 誰でも（ユーザー名検索のため） | 本人のみ |
| records | 本人 + フレンド（フレンドは一部カラムのみ） | 本人のみ |
| record_tags | records と同じ | 本人のみ |
| friendships | 当事者双方 | 当事者双方 |

フレンドが閲覧できる records のカラム:
`store_name`, `sub_category`, `photo_url`, `visited_at`（満足度・感想・タグは除外）

---

## 4. アーキテクチャ（MVVM）

```
View（SwiftUI）
  ↕ バインディング
ViewModel（@Observable）
  ↕ 非同期処理（async/await）
Repository（Supabase との通信）
  ↕ supabase-swift
Supabase
```

### 基本パターン

```swift
// ViewModel の基本形
@Observable
class HomeViewModel {
    var records: [Record] = []
    var isLoading = false

    func fetchRecords() async {
        isLoading = true
        records = await RecordRepository.fetchMyRecords()
        isLoading = false
    }
}

// View の基本形
struct HomeView: View {
    @State private var vm = HomeViewModel()

    var body: some View {
        List(vm.records) { record in
            RecordRowView(record: record)
        }
        .task { await vm.fetchRecords() }
    }
}
```

---

## 5. フォルダ構成

```
ImplovementValueOfSelect/
├── App/
│   ├── ImplovementValueOfSelectApp.swift  ← アプリエントリーポイント
│   └── ContentView.swift                  ← タブバー構成
│
├── Core/
│   ├── Supabase/
│   │   └── SupabaseClient.swift           ← Supabase初期化（シングルトン）
│   └── Models/                            ← データモデル（struct）
│       ├── Record.swift
│       ├── RecordTag.swift
│       ├── User.swift
│       └── Friendship.swift
│
├── Features/
│   ├── Auth/
│   │   ├── AuthViewModel.swift
│   │   ├── LoginView.swift
│   │   └── SignUpView.swift
│   │
│   ├── Home/                              ← タイムライン
│   │   ├── HomeViewModel.swift
│   │   ├── HomeView.swift
│   │   └── RecordRowView.swift
│   │
│   ├── RecordInput/                       ← 記録入力フロー
│   │   ├── RecordInputViewModel.swift     ← 4ステップ共通の状態管理
│   │   ├── RecordInputFlowView.swift      ← フロー全体のコンテナ
│   │   └── Steps/
│   │       ├── Step1CategoryStoreView.swift
│   │       ├── Step2TagsNoteView.swift
│   │       ├── Step3SatisfactionView.swift
│   │       └── Step4QAView.swift
│   │
│   ├── Map/
│   │   ├── MapViewModel.swift
│   │   └── MapView.swift
│   │
│   ├── Analysis/
│   │   ├── AnalysisViewModel.swift
│   │   └── AnalysisView.swift
│   │
│   └── Friend/
│       ├── FriendViewModel.swift
│       ├── FriendTimelineView.swift
│       └── FriendListView.swift
│
├── Repositories/                          ← Supabaseとの通信層
│   ├── RecordRepository.swift
│   ├── UserRepository.swift
│   └── FriendRepository.swift
│
└── Shared/
    ├── Components/                        ← 再利用UIパーツ
    │   ├── StarRatingView.swift
    │   ├── TagChipView.swift
    │   └── PhotoPickerView.swift
    └── Extensions/
        └── Date+Format.swift
```

---

## 6. 認証フロー

```
初回起動
  ↓
オンボーディング（3画面）
  ↓
サインアップ画面
  ├── Sign in with Apple  ← App Store審査上、ソーシャル認証があれば必須
  └── メール/パスワード
  ↓
users テーブルにレコード作成（username設定）
  ↓
メイン画面（タブバー）
```

---

## 7. 住所補完フロー（MapKit）

```swift
// 店名入力 → MKLocalSearch でサジェスト取得
let request = MKLocalSearch.Request()
request.naturalLanguageQuery = "麺屋 渋谷"
request.resultTypes = .pointOfInterest

let search = MKLocalSearch(request: request)
let response = try await search.start()
// response.mapItems → 店名・住所・座標が取得できる
```

---

## 8. 写真アップロードフロー（Supabase Storage）

```
ユーザーが写真を選択（PHPickerViewController）
  ↓
UIImage → JPEG に圧縮（容量削減）
  ↓
Supabase Storage にアップロード
  → パス: photos/{user_id}/{record_id}.jpg
  ↓
パスを records.photo_url に保存
```

---

## 9. フレンドタイムライン（Supabase Realtime）

```
フレンドが記録を保存
  ↓
Supabase Realtime が records テーブルの変更を検知
  ↓
自分のアプリにリアルタイム通知
  ↓
フレンドTL を更新
```

---

## 10. 確定事項（追記）

| 項目 | 決定内容 |
|---|---|
| 認証方式 | メール/パスワードのみ → Sign in with Apple 不要 |
| フレンドTL更新 | ポーリング（タブ表示時 + pull-to-refresh）。Realtime不使用 |
| 写真圧縮 | 1MB以下に圧縮してアップロード |

## 11. コスト試算

| サービス | 費用 |
|---|---|
| Supabase 無料枠 | $0/月（DB 500MB・Storage 1GB・MAU 50,000まで） |
| Supabase Pro | $25/月（スケール後） |
| MapKit | 無料 |
| Apple Developer Program | $99/年（App Store公開に必須） |

**注意：** Supabase 無料プランは1週間アクセスがないと自動停止。開発中は定期アクセスか Pro への移行が必要。
