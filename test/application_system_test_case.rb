require "test_helper"

# Chrome 158 から、Capybara 3.40 がテストのたびに送る「全サイトの保存データを消す」命令
# （Storage.clearDataForOrigin の origin: "*"）が「正しい URL ではない」と断られ、
# ブラウザーを使うテストが全部エラーになる（2026-11-30 の CI。アプリの不具合ではない）。
# gem を新しくすれば直るが、作業環境から RubyGems に届かないので、それまでのあいだ
# 「テスト用サーバーの origin を指定して消す」に置き換える。Cookie はこれまでどおり全部消す。
module ChromeStorageClearForChrome158
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super("Network.clearBrowserCookies")
    origin = Capybara.current_session.server&.base_url
    super(cmd, **params, origin: origin) if origin
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageClearForChrome158)

# 画面が書き換わるのを待つ時間。CI の遅いマシンでも落ちないよう、少し長めにする
Capybara.default_max_wait_time = 8

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [1400, 1400]

  private

  # ログイン画面から、実際に入力してログインする
  def sign_in_as(user)
    visit new_user_session_path
    fill_in "メールアドレス", with: user.email
    fill_in "パスワード", with: "password123"
    click_button "ログイン"
    assert_current_path swipe_path
  end

  # 画面の外（データベースなど）の変化を、少しのあいだ待つ
  def assert_eventually(message = "待っても条件が満たされませんでした", timeout: Capybara.default_max_wait_time)
    deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + timeout
    until yield
      flunk(message) if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
      sleep 0.1
    end
  end
end
