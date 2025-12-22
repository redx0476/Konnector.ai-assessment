require "rails_helper"

RSpec.describe User, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:school).optional }

    it do
      is_expected.to have_many(:approved_enrollments)
        .class_name("Enrollment")
        .with_foreign_key("approved_by_id")
        .dependent(:nullify)
    end

    it do
      is_expected.to have_many(:enrollments)
        .with_foreign_key("student_id")
        .dependent(:destroy)
    end

    it { is_expected.to have_many(:batches).through(:enrollments) }
  end

  describe "enums" do
    it do
      is_expected.to define_enum_for(:role)
        .with_values(admin: 0, school_admin: 1, student: 2)
    end
  end

  describe "validations" do
    subject { build(:user) }

    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_uniqueness_of(:email).case_insensitive }

    it { is_expected.to validate_presence_of(:role) }
  end

  describe "custom validations" do
    let(:school) { create(:school) }

    context "when role is school_admin" do
      it "is invalid without a school" do
        user = build(:user, role: :school_admin, school: nil)

        expect(user).not_to be_valid
        expect(user.errors[:school]).to include("must be present for school admins")
      end

      it "is valid with a school" do
        user = build(:user, role: :school_admin, school: school)

        expect(user).to be_valid
      end
    end

    context "when role is student" do
      it "is valid without a school" do
        user = build(:user, role: :student, school: nil)

        expect(user).to be_valid
      end

      it "is valid with a school" do
        user = build(:user, role: :student, school: school)

        expect(user).to be_valid
      end
    end

    context "when role is admin" do
      it "is valid without a school" do
        user = build(:user, role: :admin, school: nil)

        expect(user).to be_valid
      end
    end
  end

  describe "scopes" do
    let!(:admin) { create(:user, role: :admin) }
    let!(:school_admin) { create(:user, role: :school_admin, school: create(:school)) }
    let!(:student) { create(:user, role: :student) }

    it "returns only admins" do
      expect(User.admins).to contain_exactly(admin)
    end

    it "returns only school admins" do
      expect(User.school_admins).to contain_exactly(school_admin)
    end

    it "returns only students" do
      expect(User.students).to contain_exactly(student)
    end
  end

  describe "role predicate methods" do
    it "admin?" do
      expect(build(:user, role: :admin).admin?).to be true
    end

    it "school_admin?" do
      expect(build(:user, role: :school_admin, school: create(:school)).school_admin?).to be true
    end

    it "student?" do
      expect(build(:user, role: :student).student?).to be true
    end
  end
end
