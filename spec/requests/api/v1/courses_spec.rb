require "rails_helper"

RSpec.describe "API::V1::Courses", type: :request do
  let(:school) { create(:school) }
  let(:course) { create(:course, school: school) }
  let(:admin) { create(:user, role: :admin) }

  let(:headers) { { "X-User-Email" => admin.email } }

  it "lists courses" do
    get api_v1_courses_path, headers: headers
    expect(response).to have_http_status(:ok)
  end

  it "shows course" do
    get api_v1_course_path(course), headers: headers
    expect(response).to have_http_status(:ok)
  end

  it "creates course" do
    post api_v1_courses_path,
        params: {
          course: {
            name: "API Course",
            duration_weeks: 6,
            school_id: school.id
          }
        },
        headers: headers

    expect(response).to have_http_status(:created)
  end

end
