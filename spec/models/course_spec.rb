require 'rails_helper'

RSpec.describe Course, type: :model do
  let(:school) { create(:school) }

  subject(:course) do
    build(
      :course,
      school: school,
      name: "Ruby on Rails",
      duration_weeks: 8
    )
  end

  describe "associations" do
    it { is_expected.to belong_to(:school) }
    it { is_expected.to have_many(:batches).dependent(:destroy) }
    it { is_expected.to have_many(:enrollments).through(:batches) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }

    it do
      is_expected.to validate_presence_of(:duration_weeks)
    end

    it do
      is_expected.to validate_numericality_of(:duration_weeks)
        .is_greater_than(0)
    end

    it "validates uniqueness of name scoped to school" do
      create(:course, school: school, name: "Ruby")

      duplicate = build(:course, school: school, name: "Ruby")

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name])
        .to include("already exists in this school")
    end
  end

  describe "#to_s" do
    it "returns the course name" do
      expect(course.to_s).to eq("Ruby on Rails")
    end
  end
end
