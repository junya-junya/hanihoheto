# コンタクト申請機能の運営メモ

## 機能概要
- プロフィール一覧から他ユーザーへコンタクト申請を送れる機能を追加した
- 受験者には「新しく追加されたコンタクト申請まわりを見てください」と事前共有する想定
- 主なレビュー対象は `ContactRequestsController`、`ContactRequest`、関連マイグレーション

## 仕込んだ隙の一覧

### fat controller
- 申請作成、重複判定、承認、件数更新、メール送信までをコントローラに集約している
- 本来はコントローラが薄く、ユースケースの本体はモデルやサービスに寄るべき

### 命名が曖昧
- 一部の変数名を `x` や `p` のような意味の薄いものにしている
- 何を指しているかが読み取りづらく、レビューで命名改善を指摘してほしい

### transaction 不足
- `ContactRequest` の保存と `Profile` の件数更新を別々に実行している
- 途中で失敗すると整合性が崩れる

### 重複ロジック
- `create` と `approve` で似たようなメール送信、保存、カウンタ更新が重複している
- 責務整理や共通化の指摘を期待している

### rescue StandardError
- アクション全体を広く rescue して握りつぶしている
- 原因が隠れて調査しづらい状態

### 副作用タイミング不正
- メール送信をDB更新完了前に `deliver_now` している
- 保存失敗や途中失敗でもメールだけ飛ぶ可能性がある

### validation / DB制約不足
- `ContactRequest` に必要な validation をほぼ入れていない
- DB 側でも foreign key、unique index、check constraint などを付けていない

## 本来の修正方針
- 申請作成と承認は `ContactRequest` のメソッドや専用サービスに寄せ、コントローラは入出力だけにする
- 変数名とメソッド名は `contact_request`、`receiver_profile`、`approve_request` のように意味が分かるものへ直す
- `ContactRequest` 保存、ステータス更新、件数更新は transaction でまとめる
- メール送信は commit 後に `deliver_later` でジョブ化する
- rescue は想定している例外に限定し、失敗時はログやエラー表示を明示する
- モデルには `presence`、`inclusion`、必要に応じて `uniqueness` を追加する
- DB には foreign key、`null: false`、unique index、status 用の check constraint を追加する

## 採点補助メモ
- `fat controller`、`transaction 不足`、`副作用タイミング不正` を拾えればかなり良い
- 命名、重複ロジック、広すぎる rescue まで触れられるとレビューの質は高い
- validation と DB 制約の両方に触れられると設計面まで見えている判断材料になる
- すべてを拾えなくても、優先順位を付けて重大な問題から指摘できていれば十分評価対象になる
