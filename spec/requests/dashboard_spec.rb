require "rails_helper"

RSpec.describe "Dashboard", type: :request do
  let(:admin) { create(:user, role: :admin, password: "password123") }

  it "allows signed-in user" do
    post user_session_path, params: {
      user: { email: admin.email, password: "password123" }
    }

    get dashboard_path
    expect(response).to have_http_status(:ok)
  end

  it "redirects unauthenticated user" do
    get dashboard_path
    expect(response).to redirect_to(new_user_session_path)
  end
end
