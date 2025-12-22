require "rails_helper"

RSpec.describe "API::V1::Enrollments", type: :request do
  let(:school) { create(:school) }
  let(:course) { create(:course, school: school) }
  let(:batch) { create(:batch, course: course, max_students: 2) }

  let(:student) { create(:user, role: :student, school: school) }
  let(:school_admin) { create(:user, role: :school_admin, school: school) }

  it "student creates enrollment" do
    headers = { "X-User-Email" => student.email }

    post api_v1_enrollments_path,
         params: {
           enrollment: {
             batch_id: batch.id,
             status: "pending"
           }
         },
         headers: headers

    expect(response).to have_http_status(:created)
  end

  context "existing enrollment" do
    let!(:enrollment) { create(:enrollment, batch: batch, student: student) }

    it "school_admin approves enrollment" do
      headers = { "X-User-Email" => school_admin.email }

      patch approve_api_v1_enrollment_path(enrollment),
            headers: headers

      expect(enrollment.reload.status).to eq("approved")
    end

    it "student cannot approve enrollment" do
      headers = { "X-User-Email" => student.email }

      patch approve_api_v1_enrollment_path(enrollment),
            headers: headers

      expect(response).to have_http_status(:forbidden)
    end
  end
end
