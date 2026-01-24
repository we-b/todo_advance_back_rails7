# CLAUDE.md

このファイルはClaude Codeがこのリポジトリで作業する際のガイダンスを提供します。

## プロジェクト概要

Ruby on Rails 7.1ベースのTodoアプリケーションのバックエンドAPI。

## 開発コマンド

```bash
# テスト実行
bundle exec rspec

# 特定のテストファイル実行
bundle exec rspec spec/services/tasks/duplicate_service_spec.rb
bundle exec rspec spec/requests/tasks_spec.rb

# サーバー起動
rails server
```

## アーキテクチャ

### サービスクラスパターン

ビジネスロジックは `app/services/` 配下のサービスクラスに実装する。

```
app/services/
└── tasks/
    ├── create_service.rb
    └── duplicate_service.rb
```

**サービスクラスの規約:**
- 引数にはIDではなくオブジェクトを渡す（コントローラで取得済みのため二重クエリを防ぐ）
- `call` メソッドで実行し、Resultオブジェクトを返す
- 設定値は定数として定義し、ロジックと分離する

```ruby
# 良い例
Tasks::DuplicateService.new(task).call

# 悪い例（二重クエリが発生）
Tasks::DuplicateService.new(task_id).call
```

### 定数の定義

- マジックナンバーは使用せず、モデルまたはサービスに定数を定義する
- 例: `Task::STATUS_NOT_STARTED = 0`

### N+1対策

コントローラでの一覧取得時は `includes` を使用する。

```ruby
Task.includes(:genre).all
```

## テスト

### テストファイル構成

```
spec/
├── requests/          # 結合テスト（APIエンドポイント）
│   └── tasks_spec.rb
└── services/          # サービスクラスのユニットテスト
    └── tasks/
        └── duplicate_service_spec.rb
```

### テスト命名規約

- 日本語でテストケースを記述
- 番号付きで管理: `it '【No.1】基本的な属性が元のタスクから正しくコピーされること'`

### テストの分類

1. **正常系 - 基本動作**: 主要な機能が動作することを確認
2. **正常系 - 各属性パターン**: 各属性の値のバリエーションをテスト
3. **正常系 - エッジケース**: 境界値や特殊なケース
4. **異常系**: エラーハンドリングの確認

## API仕様

### タスク複製 API

```
POST /tasks/:id/duplicate
```

**動作:**
- 指定されたタスクを複製する
- 複製後のタスク名には「(コピー)」サフィックスが追加される
- `status` は初期値（0）にリセット
- `deadline_date` は `nil` にリセット
- `explanation`, `genre_id`, `priority` は元のタスクからコピー

**レスポンス:**
- 成功時: 200 OK + 全タスク一覧のJSON
- 失敗時: 404 Not Found（タスクが存在しない場合）

## コーディング規約

### Ruby/Rails

- 未使用の変数は削除する
- Structでメソッド風のキー名（`success?`）は避け、通常のキー名を使用してメソッドを定義する

```ruby
# 良い例
Result = Struct.new(:task, :success, keyword_init: true) do
  def success? = success
  def failure? = !success
end

# 悪い例
Result = Struct.new(:task, :success?, :failure?, keyword_init: true)
```
