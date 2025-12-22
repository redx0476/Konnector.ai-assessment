require "rails_helper"

RSpec.describe School, type: :model do
  subject(:school) do
    build(
      :school,
      name: "Test School",
      contact_email: "test@school.com",
      contact_phone: "1234567890",
      address: "Mumbai, India"
    )
  end

  describe "associations" do
    it { is_expected.to have_many(:users).dependent(:nullify) }
    it { is_expected.to have_many(:courses).dependent(:destroy) }
    it { is_expected.to have_many(:batches).through(:courses) }

    it "has many school_admins with role school_admin" do
      assoc = described_class.reflect_on_association(:school_admins)
      expect(assoc.macro).to eq(:has_many)
      expect(assoc.options[:class_name]).to eq("User")
    end
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_uniqueness_of(:name) }

    it { is_expected.to validate_presence_of(:contact_email) }
    it do
      is_expected.to allow_value("admin@school.com").for(:contact_email)
    end
    it do
      is_expected.not_to allow_value("invalid_email").for(:contact_email)
    end

    it { is_expected.to validate_presence_of(:contact_phone) }
    it { is_expected.to validate_presence_of(:address) }
  end

  describe "#to_s" do
    it "returns the school name" do
      expect(school.to_s).to eq("Test School")
    end
  end
end
