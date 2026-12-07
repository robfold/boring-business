require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
end

# Chrome 158 rejects the "*" origin that Capybara 3.40 sends to
# Storage.clearDataForOrigin when it resets the session after each test, and
# every system test then errors in teardown. Send the app's own origin instead.
# The fix for https://github.com/teamcapybara/capybara/issues/2865 is merged
# upstream but not released yet. Remove this when you upgrade past 3.40.0.
module ChromeStorageResetWithoutWildcard
  private
    def execute_cdp(cmd, params = {})
      if cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"
        origin = Capybara.current_session.server&.base_url
        return unless origin

        params = params.merge(origin: origin)
      end

      super(cmd, params)
    end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageResetWithoutWildcard)
