require "rails_helper"

RSpec.describe "Admin::Users", type: :request do
  let(:school) { create(:school) }
  let(:admin) { create(:user, role: :admin, password: "password123") }
  let(:student) { create(:user, role: :student, password: "password123") }

  let!(:user1) { create(:user, role: :student) }
  let!(:user2) { create(:user, role: :school_admin, school: school) }

  before do
    post user_session_path, params: {
      user: { email: admin.email, password: "password123" }
    }
  end

  it "loads index" do
    get admin_users_path
    expect(response).to have_http_status(:ok)
  end

  it "filters by role" do
    get admin_users_path, params: { role: "school_admin" }
    expect(response.body).to include(user2.email)
    expect(response.body).not_to include(user1.email)
  end

  it "renders new" do
    get new_admin_user_path
    expect(response).to have_http_status(:ok)
  end

  it "creates user" do
    post admin_users_path, params: {
      user: {
        email: Faker::Internet.email,
        password: "password123",
        password_confirmation: "password123",
        role: "student"
      }
    }

    expect(response).to redirect_to(admin_users_path)
  end

  it "renders edit" do
    get edit_admin_user_path(user1)
    expect(response).to have_http_status(:ok)
  end

  it "updates user" do
    patch admin_user_path(user1), params: {
      user: { email: "updated@example.com" }
    }

    expect(response).to redirect_to(admin_users_path)
  end

  it "prevents self delete" do
    delete admin_user_path(admin)
    expect(response).to redirect_to(admin_users_path)
  end

  it "blocks non-admin" do
    delete destroy_user_session_path
    post user_session_path, params: {
      user: { email: student.email, password: "password123" }
    }

    get admin_users_path
    expect(response).to redirect_to(root_path)
  end
end
