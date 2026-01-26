# 開発コマンド一覧

## テスト・Lint
### RSpec（テスト実行）
```bash
bundle exec rspec
```
- 全テストを実行
- 完了の定義の必須条件

### RSpec（特定ファイル実行）
```bash
bundle exec rspec spec/models/task_spec.rb
```

### RSpec（特定行のテスト実行）
```bash
bundle exec rspec spec/models/task_spec.rb:10
```

### RuboCop（Lint）
```bash
bundle exec rubocop
```
- コードスタイルチェック
- 完了の定義の必須条件

### RuboCop（自動修正）
```bash
bundle exec rubocop -a
```

## Rails関連
### サーバー起動
```bash
rails s
```
- 開発サーバーを起動
- http://localhost:3000 でアクセス可能

### Railsコンソール
```bash
rails c
```
- Railsコンソールを起動
- モデルやメソッドを対話的にテスト

### データベースマイグレーション
```bash
rails db:migrate
```
- マイグレーションを実行

### データベース作成
```bash
rails db:create
```

### データベースリセット
```bash
rails db:reset
```
- データベースをドロップして再作成、マイグレーション実行

### ルート確認
```bash
rails routes
```
- 定義されているルートを確認

## Bundle関連
### 依存関係インストール
```bash
bundle install
```

### Gem更新
```bash
bundle update
```

## Git関連
### ステータス確認
```bash
git status
```

### ブランチ確認
```bash
git branch
```

### コミット
```bash
git add .
git commit -m "コミットメッセージ"
```

### プッシュ
```bash
git push origin ブランチ名
```

## Linuxシステムコマンド
- `ls`: ファイル一覧
- `cd`: ディレクトリ移動
- `grep`: テキスト検索
- `find`: ファイル検索
- `cat`: ファイル内容表示
- `pwd`: 現在のディレクトリ表示
