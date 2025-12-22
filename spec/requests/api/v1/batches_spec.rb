require "rails_helper"

RSpec.describe "API::V1::Batches", type: :request do
  let(:school) { create(:school) }
  let(:course) { create(:course, school: school) }
  let(:batch) { create(:batch, course: course) }
  let(:admin) { create(:user, role: :admin) }

  let(:headers) { { "X-User-Email" => admin.email } }

  it "lists batches" do
    get api_v1_batches_path, headers: headers
    expect(response).to have_http_status(:ok)
  end

  it "shows batch" do
    get api_v1_batch_path(batch), headers: headers
    expect(response).to have_http_status(:ok)
  end

  it "creates batch" do
    post api_v1_batches_path,
        params: {
          batch: {
            name: "API Batch",
            start_date: Date.today,
            end_date: Date.today + 5.days,
            max_students: 5,
            course_id: course.id
          }
        },
        headers: headers

    expect(response).to have_http_status(:created)
  end

end
