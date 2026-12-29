#!/bin/bash
set -e

# 初期に作成されるPIDを削除する
rm -f /sakujiru/tmp/pids/server.pid

# 本番でサーバーを起動するときは、先にデータベースの表を最新にする。
# Render の無料プランには Shell が無く、手で db:migrate を流せないため。
# seeds は流さない（db/seeds.rb は、今あるデータを全部消すため）。
# データベースにつながらなくても、データベースを使わないトップは見せたいので、起動は続ける。
if [ "$RAILS_ENV" = "production" ] && [[ "$*" == *"rails server"* || "$*" == *"rails s"* || "$*" == *"puma"* ]]; then
  if ! PGCONNECT_TIMEOUT="${PGCONNECT_TIMEOUT:-10}" bundle exec rails db:migrate; then
    echo "[entrypoint] データベースの準備に失敗しました。ログインや投稿の画面はエラーになります。" >&2
    echo "[entrypoint] DATABASE_URL と、データベースが動いているか（Render の無料の PostgreSQL は作成から 30 日で期限切れ）を確かめてください。" >&2
  fi
fi

# DockerfileのCMDにセットしたすべての引数を実行する
exec "$@"
