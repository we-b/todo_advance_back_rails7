# 技術スタック

## 言語・フレームワーク
- **Ruby**: 3.2.0
- **Rails**: 7.1.0
- **データベース**: MySQL 5.5.8+（mysql2 gem使用）

## 主要Gem
### 本番環境
- `puma` (6.0+): Webサーバー
- `rack-cors`: CORS対応
- `importmap-rails`: JavaScript管理
- `turbo-rails`: Hotwire/Turbo
- `stimulus-rails`: Hotwire/Stimulus
- `jbuilder`: JSON API構築

### 開発・テスト環境
- `rspec-rails` (4.0.0): テストフレームワーク
- `pry-rails`: デバッグ用コンソール
- `debug`: デバッガ
- `web-console`: エラー画面コンソール

### テスト環境
- `capybara`: 統合テスト
- `selenium-webdriver`: ブラウザテスト
- `webdrivers`: WebDriver管理

## データベース設定
- **エンコーディング**: utf8mb4
- **接続**: TCP接続（127.0.0.1）
- **開発DB**: todo_advance_back_rails7_development
- **テストDB**: todo_advance_back_rails7_test
