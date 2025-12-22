require "rails_helper"

RSpec.describe "Enrollments", type: :request do
  let(:school) { create(:school) }
  let(:course) { create(:course, school: school) }
  let(:batch) { create(:batch, course: course) }

  let(:admin) { create(:user, role: :admin, password: "password123") }
  let(:school_admin) { create(:user, role: :school_admin, school: school, password: "password123") }
  let(:student) { create(:user, role: :student, school: school, password: "password123") }

  let!(:enrollment) { create(:enrollment, batch: batch, student: student) }

  it "student create enrollment" do
    post user_session_path, params: { user: { email: student.email, password: "password123" } }

    post batch_enrollments_path(batch)

    expect(response).to redirect_to(batch_path(batch))
  end

  it "school_admin approve" do
    post user_session_path, params: { user: { email: school_admin.email, password: "password123" } }

    patch approve_enrollment_path(enrollment)

    expect(enrollment.reload.status).to eq("approved")
  end

  it "student blocked from approve" do
    post user_session_path, params: { user: { email: student.email, password: "password123" } }

    patch approve_enrollment_path(enrollment)

    expect(response).to redirect_to(root_path)
  end
end
