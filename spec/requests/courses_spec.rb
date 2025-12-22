require "rails_helper"

RSpec.describe "Courses", type: :request do
  let(:school) { create(:school) }
  let(:course) { create(:course, school: school) }
  let(:batch) { create(:batch, course: course) }

  let(:admin) { create(:user, role: :admin, password: "password123") }
  let(:school_admin) { create(:user, role: :school_admin, school: school, password: "password123") }
  let(:student) { create(:user, role: :student, school: school, password: "password123") }

  before do
    create(:enrollment, batch: batch, student: student, status: :approved)
  end

  it "admin index" do
    post user_session_path, params: { user: { email: admin.email, password: "password123" } }
    get courses_path
    expect(response).to have_http_status(:ok)
  end

  it "school_admin create" do
    post user_session_path, params: { user: { email: school_admin.email, password: "password123" } }

    post school_courses_path(school), params: {
      course: { name: "New Course", duration_weeks: 6 }
    }

    # expect(response).to redirect_to(courses_path)
    expect(response).to redirect_to(course_path(Course.last))
  end

  it "student show approved course" do
    post user_session_path, params: { user: { email: student.email, password: "password123" } }
    get course_path(course)
    expect(response).to have_http_status(:ok)
  end
end
