require "rails_helper"

RSpec.describe "Batches", type: :request do
  let(:school) { create(:school) }
  let(:course) { create(:course, school: school) }
  let(:batch) { create(:batch, course: course) }

  let(:admin) { create(:user, role: :admin, password: "password123") }
  let(:school_admin) { create(:user, role: :school_admin, school: school, password: "password123") }
  let(:student) { create(:user, role: :student, password: "password123") }

  it "admin index" do
    post user_session_path, params: { user: { email: admin.email, password: "password123" } }
    get batches_path
    expect(response).to have_http_status(:ok)
  end

  it "student show" do
    post user_session_path, params: { user: { email: student.email, password: "password123" } }
    get batch_path(batch)
    expect(response).to have_http_status(:ok)
  end

  it "school_admin update" do
    post user_session_path, params: { user: { email: school_admin.email, password: "password123" } }

    patch batch_path(batch), params: { batch: { name: "Updated" } }

    expect(response).to redirect_to(batch_path(batch))
  end
end
