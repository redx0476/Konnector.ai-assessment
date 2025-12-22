require "rails_helper"

RSpec.describe SchoolPolicy, type: :policy do
  let(:school) { create(:school) }
  let(:other_school) { create(:school) }

  let(:admin) { create(:user, role: :admin) }
  let(:school_admin) { create(:user, role: :school_admin, school: school) }
  let(:student) { create(:user, role: :student, school: school) }

  describe "Scope" do
    let!(:schools) { [school, other_school] }

    it "admin sees all schools" do
      scope = SchoolPolicy::Scope.new(admin, School).resolve
      expect(scope).to match_array(schools)
    end

    it "school_admin sees only own school" do
      scope = SchoolPolicy::Scope.new(school_admin, School).resolve
      expect(scope).to contain_exactly(school)
    end

    it "student sees no schools" do
      scope = SchoolPolicy::Scope.new(student, School).resolve
      expect(scope).to be_empty
    end
  end

  describe "#index?" do
    it { expect(SchoolPolicy.new(admin, school).index?).to be true }
    it { expect(SchoolPolicy.new(school_admin, school).index?).to be true }
    it { expect(SchoolPolicy.new(student, school).index?).to be false }
  end

  describe "#show?" do
    it { expect(SchoolPolicy.new(admin, school).show?).to be true }
    it { expect(SchoolPolicy.new(school_admin, school).show?).to be true }
    it { expect(SchoolPolicy.new(school_admin, other_school).show?).to be false }
    it { expect(SchoolPolicy.new(student, school).show?).to be false }
  end

  describe "#create?" do
    it { expect(SchoolPolicy.new(admin, school).create?).to be true }
    it { expect(SchoolPolicy.new(school_admin, school).create?).to be false }
    it { expect(SchoolPolicy.new(student, school).create?).to be false }
  end

  describe "#update?" do
    it { expect(SchoolPolicy.new(admin, school).update?).to be true }
    it { expect(SchoolPolicy.new(school_admin, school).update?).to be true }
    it { expect(SchoolPolicy.new(school_admin, other_school).update?).to be false }
    it { expect(SchoolPolicy.new(student, school).update?).to be false }
  end

  describe "#destroy?" do
    it { expect(SchoolPolicy.new(admin, school).destroy?).to be true }
    it { expect(SchoolPolicy.new(school_admin, school).destroy?).to be false }
    it { expect(SchoolPolicy.new(student, school).destroy?).to be false }
  end
end
