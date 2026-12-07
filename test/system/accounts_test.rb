require "application_system_test_case"

class AccountsTest < ApplicationSystemTestCase
  test "a visitor signs up, signs out, and signs back in" do
    visit root_path
    assert_selector "h1", text: "Sign in"

    click_on "Sign up"
    fill_in "Email address", with: "new@example.com"
    fill_in "Password", with: "correct-horse"
    fill_in "Password confirmation", with: "correct-horse"
    click_on "Create account"

    assert_selector "h1", text: "Dashboard"
    assert_selector "#current_user", text: "new@example.com"

    click_on "Sign out"
    assert_selector "h1", text: "Sign in"

    fill_in "Enter your email address", with: "new@example.com"
    fill_in "Enter your password", with: "correct-horse"
    click_button "Sign in"

    assert_selector "h1", text: "Dashboard"
  end

  test "a wrong password keeps the visitor signed out" do
    visit root_path
    assert_selector "h1", text: "Sign in"

    fill_in "Enter your email address", with: users(:one).email_address
    fill_in "Enter your password", with: "wrong-password"
    click_button "Sign in"

    assert_selector "#alert", text: "Try another email address or password."
    assert_no_selector "#current_user"
  end
end
