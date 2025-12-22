require "rails_helper"

RSpec.describe UserPolicy, type: :policy do
  let(:school) { create(:school) }
  let(:other_school) { create(:school) }

  let(:admin) { create(:user, role: :admin) }
  let(:school_admin) { create(:user, role: :school_admin, school: school) }
  let(:student) { create(:user, role: :student, school: school) }
  let(:other_student) { create(:user, role: :student, school: other_school) }

  describe "Scope" do
    let!(:users) { [admin, school_admin, student, other_student] }

    it "admin sees all users" do
      scope = UserPolicy::Scope.new(admin, User).resolve
      expect(scope).to match_array(users)
    end

    it "school_admin sees users from same school" do
      scope = UserPolicy::Scope.new(school_admin, User).resolve
      expect(scope).to contain_exactly(school_admin, student)
    end

    it "student sees only self" do
      scope = UserPolicy::Scope.new(student, User).resolve
      expect(scope).to contain_exactly(student)
    end
  end

  describe "#index?" do
    it { expect(UserPolicy.new(admin, User).index?).to be true }
    it { expect(UserPolicy.new(school_admin, User).index?).to be false }
    it { expect(UserPolicy.new(student, User).index?).to be false }
  end

  describe "#show?" do
    it { expect(UserPolicy.new(admin, student).show?).to be true }
    it { expect(UserPolicy.new(student, student).show?).to be true }
    it { expect(UserPolicy.new(student, other_student).show?).to be false }
  end

  describe "#create?" do
    it { expect(UserPolicy.new(admin, User).create?).to be true }
    it { expect(UserPolicy.new(school_admin, User).create?).to be false }
    it { expect(UserPolicy.new(student, User).create?).to be false }
  end

  describe "#update?" do
    it { expect(UserPolicy.new(admin, student).update?).to be true }
    it { expect(UserPolicy.new(student, student).update?).to be true }
    it { expect(UserPolicy.new(student, other_student).update?).to be false }
  end

  describe "#destroy?" do
    it { expect(UserPolicy.new(admin, student).destroy?).to be true }
    it { expect(UserPolicy.new(admin, admin).destroy?).to be false }
    it { expect(UserPolicy.new(student, other_student).destroy?).to be false }
    it { expect(UserPolicy.new(school_admin, student).destroy?).to be false }
  end
end
