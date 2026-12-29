# Sakujiru – 作字クリエイター向けマッチングプラットフォーム

[![CI](https://github.com/nemdull/sakujiru-app/actions/workflows/ci.yml/badge.svg)](https://github.com/nemdull/sakujiru-app/actions/workflows/ci.yml)

作字（タイポグラフィ）クリエイターが作品を発信し、オーダーを希望する顧客とつながるためのマッチング型 SNS です。  
Tinder ライクなスワイプ UI、いいね一覧、ActionCable を用いたリアルタイム DM、PAY.JP 連携によるクレジットカード登録などを備えています。

## Deploy 
デプロイ先: https://sakujiru-web.onrender.com/

---

## 目次

1. [主な機能](#主な機能)
2. [技術スタック](#技術スタック)
3. [リポジトリ構成](#リポジトリ構成)
4. [セットアップの流れ](#セットアップの流れ)
   - [共通準備](#共通準備)
   - [ローカル環境での起動](#ローカル環境での起動)
   - [Docker での起動](#docker-での起動)
5. [データベースとシードデータ](#データベースとシードデータ)
6. [便利なコマンド](#便利なコマンド)
7. [トラブルシューティング](#トラブルシューティング)
8. [デプロイ時のヒント](#デプロイ時のヒント)
9. [参考リンク](#参考リンク)

---

## 主な機能

- **作品投稿**: 画像を複数アップロード可能なポートフォリオ投稿機能。
- **スワイプ評価**: Tailwind CSS の stack レイアウトで Tinder 風の UI を実装。
- **マッチング / いいね一覧**: リアクション履歴からお気に入りを素早く参照。（※ ベータ版 / 実装予定中）
- **リアルタイム DM**: ActionCable を用いたチャット機能。（※ ベータ版 / 実装予定中）
- **クレジットカード登録 (PAY.JP)**: トークンベースの安全な登録フロー。（※ 実装予定中、フォームはダミー）
- **検索 / 絞り込み**: Ransack による柔軟な検索。

---

## 技術スタック

| レイヤー | 技術 / バージョン |
|----------|-------------------|
| 言語 / FW | Ruby 3.4.13, Rails 8.1.4.1 |
| パッケージ管理 | Bundler 2.5.18, Yarn 1.22.x |
| データベース | PostgreSQL 13+ |
| ビルドツール | esbuild, Sass |
| UI | Tailwind CSS, DaisyUI, jQuery, Hammer.js |
| 認証 / 決済 | Devise, PAY.JP |
| メッセージング | Action Cable |
| 開発補助 | Docker / Docker Compose, Spring, Pry |

---

## リポジトリ構成

### 全体像

| パス | 概要 |
|------|------|
| `app/` | Rails の MVC コード。コントローラ・モデル・ビュー・フロントエンド資産を格納。 |
| `asset/` | シード用のサンプル画像 (`img/`) とビルド済み CSS (`css/`)・SourceMap。 |
| `bin/` | `bin/rails` など Rails が自動生成するコマンドラッパー。 |
| `config/` | ルーティング、環境設定、Capistrano のデプロイ設定。 |
| `db/` | マイグレーション・スキーマ定義・サンプルデータ (`seeds.rb`)。 |
| `lib/` | 追加タスクやライブラリの置き場（現状は空）。 |
| `public/` | エラーページ、favicon、アップロード済みファイル。 |
| `storage/` | Active Storage のローカル保存先。 |
| `test/` | Minitest のモデル / リクエスト / チャネル / ブラウザー（system）テストと、Node で動かす JavaScript のテスト。 |
| `vendor/` | `bundle config set path 'vendor/bundle'` によりインストールされた gem。 |
| `node_modules/` | Yarn で取得したフロントエンド依存。 |
| `log/`, `tmp/` | 実行時ログ、PID、キャッシュなどの一時ファイル。 |
| `Dockerfile`, `docker-compose.yml`, `entrypoint.sh` | Docker 開発環境のビルド / 起動設定。 |
| `Gemfile`, `Gemfile.lock` | Ruby 依存関係。 |
| `package.json`, `yarn.lock` | JavaScript 依存関係とビルドスクリプト。 |
| `tailwind.config.js`, `.browserslistrc` | フロントエンドビルドの設定ファイル。 |
| `.env.example`, `.ruby-version`, `Capfile`, `config/deploy/`, `erd.pdf` | 環境変数テンプレ、Ruby バージョン指定、Capistrano 設定、ER 図。 |
| `vercel.json` | Vercel にはデプロイしない、という設定だけを書いたファイル（このアプリは Rails なので Vercel では動かない。つないだままだと、push のたびに失敗の印が付く）。 |

### アプリケーションコード (`app/`)

- **controllers/**
  - `application_controller.rb`: Devise の許可パラメータを定義。
  - `cards_controller.rb`: PAY.JP でのカード登録・表示・削除を担当。
  - `chat_rooms_controller.rb`: DM ルームの作成と表示。開けるのは、自分が参加しているルームだけ。
  - `comments_controller.rb`: 投稿へのコメントの作成と削除（削除は書いた本人だけ）。
  - `matching_controller.rb`: いいね済み投稿（`Reaction`）の一覧表示。
  - `posts_controller.rb`: 投稿の作成 / 一覧 / 詳細 / 紹介文の編集 / 削除（編集と削除は持ち主だけ）、スワイプ UI、`ransack` 検索を提供。
  - `reactions_controller.rb`: スワイプ操作からのいいね / 取り消しを非同期で処理。
  - `registrations_controller.rb`, `sessions_controller.rb`: Devise の遷移先をカスタマイズ（登録・ログイン後は `swipe_path`）。
  - `top_controller.rb`: LP 表示用トップページ。
  - `users_controller.rb`: クリエイター一覧とプロフィール詳細。
  - `concerns/`: 将来の共通モジュール置き場（現状は空）。
- **models/**
  - `user.rb`: Devise 認証と投稿・コメント・リアクション・チャット・カードとの関連、プロフィール画像アップロード。
  - `post.rb`: 作字投稿本体。`arts` のネスト登録と `ransack` 用許可属性、スワイプに出す束（`swipe_deck_for`）を定義。
  - `art.rb`: 投稿画像モデル。CarrierWave + MiniMagick で 1080px にリサイズ。
  - `comment.rb`, `reaction.rb`: コメントとリアクション。`reaction` はユーザー × 投稿でユニーク（モデルの検証と、データベースのインデックスの両方）。
  - `card.rb`: PAY.JP の `customer_id` と `card_id` を保持。
  - `chat_room.rb`, `chat_room_user.rb`, `chat_message.rb`: DM のルーム・参加者・メッセージを表現。`ChatMessage` を保存すると、そのルームを開いている人にだけ Action Cable で届ける。参加していない人のメッセージは保存しない。
  - `application_record.rb`, `concerns/`: Rails 標準のベースクラスと共通モジュール置き場。
- **views/**
  - `layouts/`, `partial/`: 共通レイアウトとヘッダー / フッター、フラッシュ表示。
  - `top/`: ランディングページ。
  - `posts/`: 一覧・詳細・投稿フォーム・検索・スワイプ UI (`swipe.html.erb`)。
  - `matching/`: いいね済み投稿のカード表示とページネーション。
  - `chat_rooms/` + `chat_messages/`: DM 画面とメッセージ部分テンプレート。
  - `users/`: クリエイター一覧とプロフィール。
  - `cards/`: PAY.JP カード登録フォーム / 確認画面。
  - `devise/`: 認証画面を Tailwind ベースでカスタマイズ。
  - `kaminari/`: ページネーション用テーマ。
- **javascript/**
  - `application.js`: Turbo / jQuery / Rails UJS / ActiveStorage を初期化し、アプリ固有の JS を読み込むエントリーポイント。
  - `src/jquery.js`: jQuery を `window.$` に置く。`$` を使うスクリプトより先に読み込む必要があるので、`application.js` の先頭で読み込む。
  - `src/profile_image_upload.js`: プロフィール画像の即時プレビュー。
  - `src/swipe.js`: スワイプ UI のリアクション処理とアニメーション。
  - `src/payjp.js`: PAY.JP Elements でカード情報をトークン化。
  - `channels/`: Action Cable 用の `chat_room_channel` と `consumer`。
  - `src/chat_room.mjs`: チャット画面の購読と送信。開いている部屋だけを購読する。
  - `stylesheets/`: Tailwind エントリーポイント (`application.css`)。
- **assets/**
  - `stylesheets/`: ページ単位の SCSS。`application.scss` で束ねる。
  - `builds/`: `yarn build` 実行時に生成される JS/CSS。
  - `config/manifest.js`: Sprockets へのアセット登録。
  - `images/`: 画像のプレースホルダー。
- **uploaders/**
  - `ImageUploader`: 投稿画像をローカル or S3 に保存し、`:medium` バージョンを生成。
  - `ProfileImageUploader`: プロフィール画像用アップローダー（400px サムネイル）。
- **channels/**
  - `chat_room_channel.rb`: チャットの購読と発言。購読できるのは参加しているルームだけで、発言の書き込み先も購読中のルームに固定。
  - `application_cable/`: WebSocket 接続のベースクラス（ログインしていなければ接続を断る）。
- **helpers/**: `ApplicationHelper#user_avatar` で initials ベースの SVG アバターを生成。
- **mailers/**: `ApplicationMailer`（現状デフォルト設定）。

### 設定 (`config/`)

- `application.rb`, `environment.rb`, `environments/*.rb`: Rails 本体と環境別設定。
- `routes.rb`: 投稿・スワイプ・マッチング・DM・PAY.JP カード管理など全ルーティング。
- `database.yml`, `cable.yml`, `storage.yml`, `puma.rb`, `boot.rb`, `spring.rb`: DB 接続や Action Cable、Active Storage、Puma、Spring の基本設定。
- `credentials.yml.enc` + `master.key`: Rails 資格情報。
- `initializers/`: Devise、CarrierWave（S3/Fog 切り替えとログ抑止）、Kaminari、資産パイプラインなどの初期化処理。
- `locales/`: `ja.yml` を中心に Devise メッセージや日付表記を日本語化。`en.yml` と `devise.en.yml` も同梱。
- `deploy.rb`, `deploy/production.rb`: Capistrano 3 系の設定。Puma / Nginx / linked_dirs / SSH 鍵を指定。

### データベース (`db/`)

- `migrate/`: Devise ユーザー・プロフィール拡張、投稿 (`posts` + `arts`)、コメント、リアクション、チャット、PAY.JP カード保存など 12 本のマイグレーション。
- `schema.rb`: 現行のテーブル / インデックス定義。
- `seeds.rb`: サンプルユーザー・投稿・コメント・リアクション・チャットを生成。`asset/img/` 配下のダミー画像を読み込みつつ既存データをリセット。

### テスト (`test/`)

- `test_helper.rb`, `application_system_test_case.rb`: Minitest 設定と SystemTest ベースクラス。
- `models/`: 検証（空・長すぎる入力、重複した「いいね」）、チャットルームの検索と作成、スワイプの束の作り方。
- `controllers/`, `integration/`: ログイン必須、本人だけができる操作（投稿・コメントの削除）、登録とログインの流れ。
- `channels/`: 参加している部屋だけ購読できること、発言が購読中の部屋にだけ書き込まれること。
- `system/`: 本物のブラウザーを 3 つ開き、チャットが同じ部屋の相手にだけ届くことを確かめる。
- `javascript/`: チャット画面のスクリプト（Enter で送信、日本語入力の変換中は送らない、など）。Node の標準のテストランナーで動く。
- `fixtures/`: ユーザー・投稿・チャット関連のサンプルデータ。`files/` はアップロード用プレースホルダー。
- `mailers/`, `helpers/`: 追加テスト用の雛形。

### フロントエンド / ビルド関連

- `package.json`: esbuild + Tailwind + DaisyUI を使ったビルドスクリプト (`yarn build`, `build:js`, `build:css`) を定義。
- `yarn.lock`: Yarn のロックファイル。
- `tailwind.config.js`: カスタムテーマ（`modern` カラーパレット、フォント、DaisyUI 設定）とスキャン対象。
- `.browserslistrc`: CSS/JS トランスパイル対象ブラウザ。
- `app/assets/builds/`: `yarn build` 実行後に生成されるバンドル成果物。本番はここに置いたファイルをそのまま配るので、`app/javascript/` を直したら `yarn build` の結果もコミットする。

### デプロイ / 開発環境

- `Dockerfile`: Ruby 3.4.13 ベースで Yarn を導入し、Bundle / Yarn install を済ませるビルド。
- `docker-compose.yml`: Rails + PostgreSQL のローカル開発向け構成。
- `entrypoint.sh`: Docker 起動時に残留 PID を削除してからコマンド実行。
- `Capfile`: Capistrano プラグイン（rbenv, bundler, rails, puma, nginx）読み込み。

### 補助ディレクトリ・ファイル

- `asset/css`: Tailwind とは別に書き出されたページ単位のプレーン CSS と SourceMap。
- `asset/img/avater`, `asset/img/typography`: `seeds.rb` が読み込むダミー画像セット。
- `public/`: エラーページ (`404.html` など)、`uploads/`（CarrierWave の保存先）。
- `bin/`: `bin/rails`, `bin/setup`, `bin/yarn` などのスクリプト群。
- `lib/assets`, `lib/tasks`: 追加アセットや Rake タスクの置き場（現在は空）。
- `.env.example`: DB や API キー設定のテンプレート。
- `.ruby-version`: プロジェクト推奨 Ruby バージョン (`3.4.13`)。
- `.bundle/`: Bundler の設定キャッシュ。
- `erd.pdf`: アプリケーション全体の ER 図。

---

## セットアップの流れ

### 共通準備

| 必須ツール | 推奨バージョン | 備考 |
|------------|----------------|------|
| Git | 最新 | ソース管理 |
| Node.js | 18.x 以上 | LTS 推奨 (nvm / asdf 対応) |
| Yarn | 1.22.x (Classic) | `corepack prepare yarn@1.22.22 --activate` 等 |
| PostgreSQL | 13 以上 | ローカル or Docker |

以降、自分に合った環境（ローカル / Docker）を選んでセットアップしてください。

---

### ローカル環境での起動

1. **Ruby / Bundler の準備**
   ```bash
   rbenv install 3.4.13            # 未インストールの場合
   rbenv local 3.4.13
   gem install bundler -v 2.5.18
   bundle config set path 'vendor/bundle'
   bundle _2.5.18_ install
   ```

2. **JavaScript 依存関係**
   ```bash
   yarn install
   ```

3. **CSS/JS アセットのビルド (初回または変更時)**
   ```bash
   yarn build          # JS + CSS を一括ビルド
   # または必要な方だけ
   yarn build:js
   yarn build:css
   ```
   - `yarn build:css` は Tailwind CLI (`tailwindcss`) を用いて `app/javascript/stylesheets/application.css` をビルドし、`app/assets/builds/application.css` に出力します。

4. **環境変数ファイルを作成**
   ```bash
   cp .env.example .env
   ```
   - ローカルの PostgreSQL を利用する場合は、自身の OS ユーザー名に合わせて `DATABASE_USERNAME` / `DATABASE_PASSWORD` を設定してください。  
   - `postgres` ロールを使用したい場合は `createuser -s postgres` でロールを追加します。

5. **データベースの初期化**
   ```bash
   bin/rails db:setup
   ```

6. **アプリケーションの起動**
   ```bash
   bin/rails server           # http://localhost:3000
   ```

7. **アセットのライブビルド (必要に応じて)**
   ```bash
   yarn build:js:watch
   yarn build:css:watch
   ```

---

### Docker での起動

Docker 上で Rails / PostgreSQL をまとめて起動する場合の手順です。

1. **初回ビルド**
   ```bash
   docker compose build
   ```
   - 以前 Ruby 2.7 系のイメージを利用していた場合は `docker compose build --no-cache web` を実行して最新の Ruby 3.4.13 / Bundler 2.5.18 を反映させてください。

2. **コンテナの起動**
   ```bash
   docker compose up -d
   ```
   - 警告を避けたい場合は `docker-compose.yml` 先頭の `version: '3'` 行を削除しておきます (Compose v2 では不要)。

3. **依存関係のインストール (Web コンテナ内)**
   ```bash
   docker compose exec web bundle _2.5.18_ install
   docker compose exec web yarn install
   docker compose exec web yarn build
   ```
   - CSS の更新のみ行う場合は `docker compose exec web yarn build:css` を利用してください。

4. **データベース初期化**
   ```bash
   docker compose exec web bin/rails db:setup
   ```

5. **アプリケーション確認**
   - ブラウザで `http://localhost:3000` を開きます (web サービスが `3000:3000` で公開されます)。
   - Rails サーバーを前面で確認したい場合:
     ```bash
     docker compose logs -f web
     docker compose exec web bin/rails server -b 0.0.0.0
     ```

6. **停止 / 再起動**
   ```bash
   docker compose down             # 停止
   docker compose up -d            # 再起動
   ```

---

## データベースとシードデータ

- シードは `bin/rails db:seed` (または `db:setup`) で投入されます。
- サンプルデータでは `asset/img/avater` の画像をクリエイターのプロフィールに、`asset/img/typography` の画像を作品に紐付けます。適宜ご自身の素材に差し替えてください。
- Docker 利用時は `docker compose exec db psql -U postgres -d sakujiru_development` で DB にアクセスできます。
- Docker 利用時は `docker compose exec db psql -U postgres -d sakujiru_development` で DB にアクセスできます。
  - `\l` で DB 一覧、`\dt` でテーブル一覧を確認。
  - ローカル環境から Docker の DB に接続する場合は `.env` 内で `DATABASE_HOST=db`, `DATABASE_USERNAME=postgres`, `DATABASE_PASSWORD=` を設定してください。

---

## UI テーマとスタイル

- Tailwind CSS 3 + daisyUI 4 の「modern」テーマを定義しています。カラーパレットは `tailwind.config.js` の `daisyui.themes` で調整できます。
- グローバルスタイルやカスタムコンポーネントは `app/javascript/stylesheets/application.css` の `@layer base` / `@layer components` で管理しています。必要に応じて `surface-card` や `btn-modern` などのユーティリティクラスを追加してください。
- テーマカラーを変更した場合は `yarn build:css` を実行して `app/assets/builds/application.css` を再生成します。

---

## 機能ステータス

| 機能 | 状態 | 補足 |
|------|------|------|
| 作品投稿 / 一覧 / 検索 | 利用可能 | いいね・コメント・詳細表示を含む |
| スワイプ (Like / Dislike) | 利用可能 | `/swipe` でカードをスワイプ可能 |
| いいね一覧 | ベータ | サンプルデータを初期投入済み |
| マッチング通知 / DM | 実装予定中 | 画面には注意書きを表示中 |
| チャット画面 | ベータ | 同じ部屋を開いている相手に、その場で届く。読み書きできるのは部屋の参加者だけ |
| クレジットカード登録 | 実装予定中 | PAY.JP 連携用フォームはダミー |
| シードデータ | 利用可能 | `asset/img/avater` / `asset/img/typography` の画像を使用 |

---

## テストと CI

プルリクエストと `main` への push のたびに、GitHub Actions（`.github/workflows/ci.yml`）が次を順に実行します。

1. JavaScript のテスト（`yarn test`）
2. マイグレーションを最初から最後まで流す
3. `db/schema.rb` からデータベースを作り直して、Rails のテスト（`bin/rails test`）
4. ブラウザーを使うテスト（`bin/rails test:system`）

テストで守っていること:

- チャットは、部屋の参加者だけが読める・書ける（部屋の番号を知っていても、参加していなければ開けない・購読できない）
- 投稿とコメントを消せるのは、書いた本人だけ
- 「いいね」は 1 つの投稿に 1 人 1 つ（データベースのユニークインデックスでも保証）
- 空のコメント・空のメッセージ・長すぎる入力は保存しない

テストでは画像の加工（ImageMagick）を行わず、アップロードしたファイルは `tmp/test_uploads/` に置きます。

---

## 便利なコマンド

| 目的 | ローカル | Docker |
|------|----------|--------|
| DB 初期化 | `bin/rails db:setup` | `docker compose exec web bin/rails db:setup` |
| マイグレーション | `bin/rails db:migrate` | 同左 |
| テスト実行 | `bin/rails test` / `bundle exec rake test` | `docker compose exec web bin/rails test` |
| ブラウザーを使うテスト | `bin/rails test:system`（Chrome が必要） | — |
| JavaScript のテスト | `yarn test` | `docker compose exec web yarn test` |
| Spring 停止 | `bin/spring stop` | `docker compose exec web bin/spring stop` |
| アセットビルド | `yarn build`, `yarn build:js`, `yarn build:css` | `docker compose exec web yarn build` など |
| Rails コンソール | `bin/rails console` | `docker compose exec web bin/rails console` |

---

## トラブルシューティング

- **`A server is already running` が表示される**
  ```bash
  rm -f tmp/pids/server.pid
  bin/rails server
  # Docker の場合
  docker compose exec web rm -f tmp/pids/server.pid
  docker compose exec web bin/rails server -b 0.0.0.0
  ```

- **Bundler / Ruby バージョン不一致 (Docker)**
  - 古いイメージが残っている場合、`docker compose build --no-cache web` を実行して再ビルドします。
  - コンテナ内で `gem install bundler -v 2.5.18` を行う必要があれば、`docker compose exec web gem install bundler -v 2.5.18` を実行してください。

- **PostgreSQL に接続できない**
  - ローカルでは `createuser -s postgres` や `.env` の `DATABASE_USERNAME`/`DATABASE_PASSWORD` の調整が必要な場合があります。
  - Docker ではコンテナが起動しているか (`docker compose ps`) を確認し、必要に応じて `.env` でホスト名を `db` に設定します。

- **シード時に画像が無いと言われる**
  - `db/dummy_images` に `1.jpg` 〜 `6.jpg` を配置するか、空のままでも実行は続行します（ユーザーの画像は `nil` になります）。

- **`cannot load such file -- sassc` が表示される**
  - `yarn build` が未実行で `app/assets/builds/application.css` が存在しない場合に発生します。`yarn build` または `yarn build:css` を実行してからサーバーを再起動してください。
- **スタイルが反映されない**
  - Tailwind のビルド結果 (`app/assets/builds/application.css`) が古い可能性があります。`yarn build:css` または Docker 環境では `docker compose exec web yarn build:css` を実行し、ブラウザのキャッシュをクリアして再読み込みしてください。

- **Yarn のネットワークエラー**
  - プロキシ / VPN を解除する、もしくは `yarn install --network-timeout 600000` を試してください。

- **Docker 環境が不安定 / クリーンにしたい**
  1. `docker compose down --volumes`
  2. `docker compose up -d --build`
  3. `docker compose exec web yarn build`
  4. `docker compose exec web bin/rails db:drop db:create db:migrate db:seed`
  5. `docker compose exec web bin/rails server -b 0.0.0.0`
  - `db:seed` では作例となるユーザー・作品・コメント・いいね・チャットが自動生成され、いいね一覧にもデータが表示されます。

---

## デプロイ時のヒント

1. 依存関係を production 向けにインストール
   ```bash
   bundle _2.5.18_ install --without development test
   yarn install --production
   ```
2. アセットのプリコンパイル
   ```bash
   RAILS_ENV=production bundle exec rake assets:precompile
   ```
3. マイグレーション
   ```bash
   RAILS_ENV=production bin/rails db:migrate
   ```
4. アプリケーションサーバー (Puma 等) を再起動

本番で使える環境変数:

| 変数 | 既定 | 用途 |
|------|------|------|
| `FORCE_SSL` | `true` | Cookie に Secure を付け、HSTS を返す。TLS を手前のプロキシが受け持つ前提。HTTP のまま動かすときだけ `false` |
| `RAILS_LOG_LEVEL` | `info` | ログの細かさ。調べものをするときだけ `debug` |
| `PAYJP_SECRET_KEY` | なし | PAY.JP の秘密鍵。未設定のときは、カードの登録画面でお知らせを出して戻る |

---

## Render へのデプロイ (Docker 利用時の例)

Render では Dockerfile をそのまま使用して Rails + PostgreSQL をホストできます。以下は最小構成の手順です。

1. **Render アカウント作成・GitHub 連携**
   - Render ダッシュボードで「New +」→「Web Service」→ GitHub リポジトリを選択。
   - Environment: `Docker`
   - Branch: デプロイしたいブランチ (例: `main`)
   - Region は任意の近いリージョンを選択します。

2. **環境変数 (Environment Variables) の設定**
   - `RAILS_ENV=production`
   - `RAILS_MASTER_KEY` (credentials を使用している場合に必須)
   - PAY.JP など外部サービスの API キーも必要に応じて登録。

3. **PostgreSQL を作成**
   - Render の「New +」→「PostgreSQL」で DB を作成。
   - Web Service の環境変数に `DATABASE_URL` が自動で連携されます。`config/database.yml` は `DATABASE_URL` を優先するため追加設定は不要です。

4. **データベースの準備**
   - 起動のたびに `entrypoint.sh` が `db:migrate` を流すので、手での作業は不要です（無料プランには Shell がありません）。
   - データベースにつながらないときも起動は続き、トップだけが開きます。ログインや投稿の画面はエラーになるので、「Logs」の `[entrypoint]` の行を確かめてください。
   - `db/seeds.rb` は、今あるデータを全部消してから見本を入れます。本番では流さないでください。
   - Render の無料の PostgreSQL は、作成から 30 日で期限切れになります（[Render のドキュメント](https://render.com/docs/free)）。

5. **アセットプリコンパイル**
   - 現行の Dockerfile には `yarn build` が含まれているため追加作業は不要です。
   - もし独自に `assets:precompile` が必要な場合は Dockerfile のビルドステップに追加するか、初回デプロイ後に `bundle exec rails assets:precompile` を実行します。

6. **ログ / 再デプロイ**
   - Render ダッシュボードの「Logs」で Puma のログを確認できます。
   - GitHub と連携していれば、push すると自動で再デプロイが走ります。連携していないときは「Manual Deploy」→「Deploy latest commit」を選択してください。

> 💡 `docker-compose.yml` に記載したボリューム (`./tmp/db` など) は Render では利用されません。永続化は Render の管理する PostgreSQL を使う構成に切り替えてください。

---

## 参考リンク

- リポジトリ: <https://github.com/nemdull/sakujiru-app>
- Qiita 記事: <https://qiita.com/nemdull/items/4ca51b8f9a2e814ed0a1>
- Rails ガイド: <https://railsguides.jp/>
- PAY.JP ドキュメント: <https://pay.jp/docs/>

不明点があれば Issue / PR でお気軽に連絡してください。Happy coding!
