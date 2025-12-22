require "rails_helper"

RSpec.describe CoursePolicy, type: :policy do
  let(:school) { create(:school) }
  let(:other_school) { create(:school) }

  let(:course) { create(:course, school: school) }
  let(:other_course) { create(:course, school: other_school) }

  let(:batch) { create(:batch, course: course) }

  let(:admin) { create(:user, role: :admin) }
  let(:school_admin) { create(:user, role: :school_admin, school: school) }
  let(:student) { create(:user, role: :student, school: school) }
  let(:other_student) { create(:user, role: :student, school: other_school) }

  before do
    create(:enrollment, batch: batch, student: student, status: :approved)
  end

  describe "Scope" do
    it { expect(CoursePolicy::Scope.new(admin, Course).resolve).to match_array([course, other_course]) }
    it { expect(CoursePolicy::Scope.new(school_admin, Course).resolve).to contain_exactly(course) }
    it { expect(CoursePolicy::Scope.new(student, Course).resolve).to contain_exactly(course) }
  end

  describe "#index?" do
    it { expect(CoursePolicy.new(admin, course).index?).to be true }
    it { expect(CoursePolicy.new(student, course).index?).to be true }
  end

  describe "#show?" do
    it { expect(CoursePolicy.new(admin, course).show?).to be true }
    it { expect(CoursePolicy.new(school_admin, course).show?).to be true }
    it { expect(CoursePolicy.new(student, course).show?).to be true }
    it { expect(CoursePolicy.new(student, other_course).show?).to be false }
  end

  describe "#create?" do
    it { expect(CoursePolicy.new(admin, course).create?).to be true }
    it { expect(CoursePolicy.new(school_admin, course).create?).to be true }
    it { expect(CoursePolicy.new(student, course).create?).to be false }
  end

  describe "#update?" do
    it { expect(CoursePolicy.new(admin, course).update?).to be true }
    it { expect(CoursePolicy.new(school_admin, course).update?).to be true }
    it { expect(CoursePolicy.new(student, course).update?).to be false }
  end

  describe "#destroy?" do
    it { expect(CoursePolicy.new(admin, course).destroy?).to be true }
    it { expect(CoursePolicy.new(school_admin, course).destroy?).to be true }
    it { expect(CoursePolicy.new(school_admin, other_course).destroy?).to be false }
  end
end
