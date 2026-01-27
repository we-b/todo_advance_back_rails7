# コードスタイルと規約

## 基本原則
- **SOLID原則**を遵守
- **Rails Way**に従う
- **TDD（テスト駆動開発）**: Red → Green → Refactor サイクル
- **Fat Model, Skinny Controller**アーキテクチャ
- **Single Responsibility Principle**: クラス・メソッドは単一責任を持つ

## ネーミング規約
### モデル
- 単数形、PascalCase（例: `Task`, `Genre`）
- 定数は大文字スネークケース（例: `STATUS_NOT_STARTED`）

### サービスクラス
- 名前空間を使用（例: `Tasks::CreateService`, `Tasks::DuplicateService`）
- `call`メソッドで処理を実行
- `ServiceResult`オブジェクトを返す（success/failure, data, errors）

### コントローラ
- 複数形、snake_case（例: `tasks_controller.rb`）
- RESTfulな設計
- ビジネスロジックはサービスクラスに委譲

### 変数
- snake_caseを使用
- フロントエンドとの連携ではcamelCaseをsnake_caseに変換（例: `genreId` → `genre_id`）

## テスト規約
### RSpec
- `describe`でグループ化
- 日本語でテストケースを記述可能
- `let`でテストデータを定義
- `expect`で検証
- テストタイプを明示（例: `type: :model`, `type: :service`）

### テストファイル構成
```
spec/
  models/        # モデルのテスト
  services/      # サービスのテスト
  requests/      # APIリクエストのテスト
```

## コード構成
### サービスパターン
```ruby
class Namespace::ServiceName
  def initialize(params)
    @params = params
  end

  def call
    # 処理
    if success
      ServiceResult.new(success: true, data: data)
    else
      ServiceResult.new(success: false, errors: errors)
    end
  end

  private

  def helper_method
    # ヘルパーメソッド
  end
end
```

### ServiceResult
- `success?` / `failure?`メソッドで成否判定
- データとエラーメッセージを保持

## その他の規約
- コミットメッセージは日本語可
- RuboCopの設定ファイルは未設定（プロジェクトにカスタム設定なし）
