# アーキテクチャとコードベース構造

## ディレクトリ構造
```
/workspaces/todo_advance_back_rails7/
├── app/
│   ├── controllers/      # コントローラ層
│   │   ├── concerns/
│   │   ├── application_controller.rb
│   │   ├── tasks_controller.rb
│   │   └── genres_controller.rb
│   ├── models/           # モデル層（ドメインロジック）
│   │   ├── concerns/
│   │   ├── application_record.rb
│   │   ├── task.rb
│   │   └── genre.rb
│   ├── services/         # サービス層（ビジネスロジック）
│   │   ├── tasks/
│   │   │   ├── create_service.rb
│   │   │   └── duplicate_service.rb
│   │   └── service_result.rb
│   ├── views/            # ビュー（JSON）
│   ├── helpers/
│   ├── jobs/
│   ├── mailers/
│   ├── channels/
│   ├── assets/
│   └── javascript/
├── config/               # 設定ファイル
│   ├── routes.rb
│   ├── database.yml
│   └── ...
├── db/                   # データベース関連
│   ├── migrate/
│   └── schema.rb
├── spec/                 # テストコード
│   ├── models/
│   ├── services/
│   │   └── tasks/
│   ├── requests/
│   ├── spec_helper.rb
│   └── rails_helper.rb
├── CLAUDE.md            # Claude用開発ガイド
├── Gemfile
└── README.md
```

## アーキテクチャパターン

### レイヤー構成
1. **Controller層** (Skinny)
   - リクエストの受付とレスポンス
   - パラメータのバリデーション
   - サービス層への委譲
   - 例: `TasksController`

2. **Service層** (ビジネスロジック)
   - 複雑なビジネスロジックの実装
   - トランザクション管理
   - 複数モデルの協調処理
   - 例: `Tasks::CreateService`, `Tasks::DuplicateService`

3. **Model層** (Fat Model)
   - データの永続化
   - データの検証
   - ドメインロジック
   - アソシエーション定義
   - 例: `Task`, `Genre`

### サービスパターン
- サービスクラスは`名前空間::アクション名Service`の形式
- `call`メソッドで処理を実行
- `ServiceResult`オブジェクトで結果を返す
- コントローラーからはサービスを呼び出すのみ

## モデル関連

### Task モデル
- ジャンルに属する（`belongs_to :genre`）
- 優先度: enum定義（low: 0, medium: 1, high: 2）
- ステータス: 定数定義（`STATUS_NOT_STARTED = 0`）

### Genre モデル
- タスクを複数持つ（推測）

## API設計
- **形式**: JSON API
- **ルーティング**: RESTful設計
- **CORS**: 有効化済み（rack-cors）
- **認証**: CSRF検証スキップ（`skip_before_action :verify_authenticity_token`）

### エンドポイント例
```
POST   /tasks                    # タスク作成
GET    /tasks                    # タスク一覧
PATCH  /tasks/:id                # タスク更新
DELETE /tasks/:id                # タスク削除
POST   /tasks/:id/status         # ステータス更新
POST   /tasks/:id/duplicate      # タスク複製
```

## 開発ワークフロー
1. GitHub Issueを受け取る
2. `/create-gh-branch`でブランチ作成
3. TDDサイクルで実装（Red → Green → Refactor）
4. セルフレビュー実施
5. ユーザー承認後コミット

## 命名規則
- **Controller**: 複数形（`TasksController`）
- **Model**: 単数形（`Task`）
- **Service**: 名前空間付き（`Tasks::CreateService`）
- **パラメータ変換**: camelCase（フロント）→ snake_case（バック）
