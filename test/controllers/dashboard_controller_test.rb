require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "show sends a signed-out visitor to sign in" do
    get root_path
    assert_redirected_to new_session_path
  end

  test "show renders for a signed-in user" do
    sign_in_as users(:one)

    get root_path

    assert_response :success
    assert_select "#current_user", users(:one).email_address
  end
end
