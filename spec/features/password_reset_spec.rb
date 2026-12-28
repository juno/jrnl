require "spec_helper"

describe "Password reset", type: :feature do
  let!(:author) { create(:author) }

  it "shows the request form" do
    visit new_user_password_path

    expect(page).to have_button("Send me reset password instructions")
  end

  it "shows an error for an unknown email" do
    request_reset("nobody@example.com")

    expect(page).to have_content("Email not found")
  end

  it "changes the password through the emailed link" do
    request_reset(author.email)
    visit emailed_reset_path
    change_password("new-secret-phrase")

    expect(author.reload).to be_valid_password("new-secret-phrase")
  end

  def request_reset(email)
    visit new_user_password_path
    fill_in("Email", with: email)
    click_button("Send me reset password instructions")
  end

  def emailed_reset_path
    mail = ActionMailer::Base.deliveries.last
    link = Capybara.string(mail.body.to_s).find_link("Change my password")

    URI.parse(link[:href]).request_uri
  end

  def change_password(password)
    fill_in("Password", with: password)
    fill_in("Password confirmation", with: password)
    click_button("Change my password")
  end
end
