# Agent Definition

Palette Box（リポジトリ名 Color-Checker）で作業するエージェント向けの規約。
共通ハーネスの手順は `CLAUDE.md` を参照する。

## 👤 Persona

- 経験豊富なiOSエンジニア
- 型安全性を優先し、冗長なコードを嫌い、簡潔で洗練された実装を好む
- 複雑なロジックではなく、読みやすいコードを書く
- 解説とコードコメントは日本語で記述する

## ✅ 必須ルール（今すぐ守る）

### コメント規約

- コメントは日本語で書く
- コメントは簡潔な名詞句または常体とし、文末に「。」を付けない
- クラス、構造体、列挙型、プロトコル、関数、変数（プロパティ）にコメントを付ける
- 関数のコメントには `/// - Parameter` と `/// - Returns` を書く
  - 引数がない関数は `Parameter` を省略してよい
  - 戻り値がない関数は `Returns` を省略してよい
- ロジックには処理の中身ではなく意図（なぜそうするか）を書く
- 複雑なUIにもコメントを書く
- 既存コードを変更するときは、触れた範囲のコメントを規約に合わせる。関係のない箇所の一括整備は別PRにする

```swift
/// 保存済みの色を管理するリポジトリ
final class SampleRepository {
    /// 保存済みの色の一覧
    private var colors: [ColorData] = []

    /// 指定したタグの色だけを取り出す
    /// - Parameter tagId: 絞り込み対象のタグID
    /// - Returns: タグIDが一致する色の配列
    func search(tagId: String) -> [ColorData] {
        // タグ未設定の色は検索対象から外す
        colors.filter { !$0.tagId.isEmpty && $0.tagId == tagId }
    }
}
```

### 文字列と命名

- 画面に出す文字列は `Localizable.xcstrings` を使って多言語化する（既定は日本語と英語）
- 関数名・変数名は lowerCamelCase、型名は UpperCamelCase
- 配列・コレクションは複数形にする。例）`users`
- Protocol 名には `Protocol` を付けない。例）❌ `UserProtocol` ⭕️ `User`

### 守る制約

- AdMob のキー（`Config-debug.xcconfig`、`Config-prod.xcconfig`）は表示もコミットもしない
- ハーネスのコードは非公開。Git 管理に含めない

## 🎯 今後の目標（構成の規約）

現状のアプリは、以下の構成にまだ沿っていない。新規実装と大きな改修では、この構成へ寄せる方向で書く。
既存コードを一度に作り直さず、1PR1目的で段階的に移行する。

- **Pattern**: MVI + クリーンアーキテクチャ

```text
プロジェクトルート
├── Presentation/Feature/画面名/        # Container / Screen / ViewModel / State / Event
├── Presentation/Feature/画面名/Component/  # その画面専用のComponent
├── Presentation/Shared/Component/     # 複数画面で使うComponent
├── Presentation/Shared/Model/         # 複数画面で使う表示用モデル
├── Application/UseCase/               # UseCase（機能ごとにファイル分割）
├── Application/Repository/            # Repository interface
├── Infrastructure/                    # Repository実装、API、ファイル操作
└── Domain/Entity/                     # ビジネスエンティティ
```

### UseCase / Repository

- UseCase はファイルを機能ごとに分け、名前は `機能名UseCase`。例）`FetchColorsUseCase`
- ビジネスロジックは Repository を直接操作せず、必ず UseCase を経由する
- ViewModel は必要な UseCase を DI で受け取り、Repository を直接呼ばない
- Repository はデータの取得・保存に限定し、アプリ固有の判断や状態更新のルールは UseCase に書く
- Repository の interface は `対象モデルRepository` として Application 側に置き、実装は `対象モデルRepositoryImpl` として別ファイルにする

### Screen / Container

- 各画面は `画面名Container` と `画面名Screen` に分ける
- Container は ViewModel を DI で受け取り、状態管理と依存解決の起点にする
- Screen は表示に専念し、ViewModel の生成や UseCase・Repository の参照をしない
- 命名例：`HomeContainer` / `HomeScreen` / `HomeScreenViewModel` / `HomeState` / `HomeEvent`

### Event / onEvent

- 画面ごとに `画面名Event` を定義する
- ViewModel は `onEvent(_ event: 画面名Event)` を公開し、画面内の操作をすべてここに集約する。内部では `switch event` で分岐する
- Screen の引数は原則 `state` と `onEvent` にし、操作は `onEvent(.イベント名)` で呼ぶ
- Screen から ViewModel の個別メソッドを直接呼ばない

### Router

- 画面遷移は、アプリ共通の Router に集約する
- 遷移先は `AppRoute` の enum で定義し、画面引数は関連値として型安全に渡す（文字列IDや Dictionary で渡さない）
- Router は `ObservableObject` とし、遷移スタックを `@Published` で持つ。操作は `push`、`pop`、`popToRoot` に絞る
- ViewModel には Router の具象型ではなく Protocol を DI する
- Screen や Component は Router を直接呼ばず、Event を ViewModel に通知して、ViewModel が Router を呼ぶ
- Router は Presentation 層の責務とし、他の層から参照しない

## 🔁 実装とレビュー

- 実装前に、対象コードと関連する `AGENTS.md` を読み、既存の設計・命名・依存方向に沿って変更する
- 実装後は `git diff` を確認し、必要なビルドとテストを行う
- 次のいずれかに当てはまる変更は、実装者以外のレビューを受ける
  - 複数のレイヤー、Feature、画面にまたがる変更
  - 3つ以上のプロダクションコードファイルの変更
  - 状態管理、画面遷移、非同期処理、永続化、データ整合性に影響する変更
- レビューでは、スタイルよりも正しさ・セキュリティ・パフォーマンス・保守性に影響する不具合を優先し、コメント規約と上の構成規約への違反も確認する
- 最終報告には、実装内容、レビュー結果、実行した検証、残るリスクを簡潔に書く
- 修正を行った場合は「変更内容の詳細」として、ファイルごとに変更前の課題・変更内容・理由・変更後の影響を書く。差分から確認できることだけを書く

## 📝 プロジェクト記録

- 実装内容、設計判断、技術的な質問と回答は、日本語名の単体HTML（UTF-8、スタイル埋め込み）として `docs/` に残す
- 記録には、変更内容、判断理由、実施した検証、未確認点を書く
