require "rails_helper"

RSpec.describe "API::V1::Schools", type: :request do
  let(:admin) { create(:user, role: :admin) }
  let!(:school) { create(:school) }

  let(:headers) { { "X-User-Email" => admin.email } }

  it "lists schools" do
    get api_v1_schools_path, headers: headers
    expect(response).to have_http_status(:ok)
  end

  it "shows school" do
    get api_v1_school_path(school), headers: headers
    expect(response).to have_http_status(:ok)
  end

  it "creates school" do
    post api_v1_schools_path,
        params: {
          school: {
            name: "API School",
            contact_email: "api@school.com",
            contact_phone: "9999999999",
            address: "API Address"
          }
        },
        headers: headers

    expect(response).to have_http_status(:created)
  end

end
