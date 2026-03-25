# はにほへと

Rails 7.1 + Devise + PostgreSQL 構成のサンプルアプリです。このプロジェクトはコードレビュー試験用のプロジェクトです。

## 機能

- Deviseによるメールアドレス認証
- `User` に紐づく `Profile` の自動作成
- 自分のプロフィール編集
- 他ユーザーのプロフィール一覧表示
- RSpecによるモデル・リクエスト・システムテスト

## 起動

```bash
docker compose up --build
```

アプリは `http://localhost:3002` で確認できます。

必要ならホスト側の公開ポートは `HANIHOHETO_WEB_PORT=3100 docker compose up --build` のように変更できます。

`web` サービス起動時に `bundle install` と `rails db:prepare` が自動で実行されます。

## テスト

```bash
docker compose run --rm -e RAILS_ENV=test web bundle exec rails db:prepare
docker compose run --rm -e RAILS_ENV=test web bundle exec rspec
```

## 主な画面

- `/users/sign_up`: 新規登録
- `/users/sign_in`: ログイン
- `/profiles`: プロフィール一覧
- `/my_profile/edit`: 自分のプロフィール編集
