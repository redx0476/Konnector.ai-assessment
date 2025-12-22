require "rails_helper"

RSpec.describe "Schools", type: :request do
  let(:school) { create(:school) }
  let(:admin) { create(:user, role: :admin, password: "password123") }
  let(:school_admin) { create(:user, role: :school_admin, school: school, password: "password123") }
  let(:student) { create(:user, role: :student, password: "password123") }

  it "admin index" do
    post user_session_path, params: { user: { email: admin.email, password: "password123" } }
    get schools_path
    expect(response).to have_http_status(:ok)
  end

  it "school_admin show own school" do
    post user_session_path, params: { user: { email: school_admin.email, password: "password123" } }
    get school_path(school)
    expect(response).to have_http_status(:ok)
  end

  it "student blocked" do
    post user_session_path, params: { user: { email: student.email, password: "password123" } }
    get schools_path
    expect(response).to redirect_to(root_path)
  end
end
