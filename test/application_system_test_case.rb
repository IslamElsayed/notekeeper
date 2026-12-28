require "test_helper"

# Capybara 3.40 resets Chrome sessions with the CDP call
# Storage.clearDataForOrigin(origin: "*"), which current Chrome rejects as an
# invalid URL, so cookies (and the Devise session) leaked between tests.
# Clear every cookie through Network.clearBrowserCookies instead.
module ChromeSessionResetFix
  private
    def execute_cdp(cmd, params = {})
      return super("Network.clearBrowserCookies") if cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

      super
    end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeSessionResetFix)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  # Chrome's password manager can open a "password found in a data breach"
  # dialog after signing in, which silently swallows later clicks. Turn it off.
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1000 ] do |options|
    options.add_preference("credentials_enable_service", false)
    options.add_preference("profile.password_manager_enabled", false)
    options.add_preference("profile.password_manager_leak_detection", false)
  end

  def sign_in_as(user, password: "kept-notes-2018")
    visit new_user_session_path
    fill_in "Email", with: user.email
    fill_in "Password", with: password
    click_on "Log in"
    assert_text user.email
  end
end
