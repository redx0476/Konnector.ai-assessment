require "rails_helper"

RSpec.describe BatchPolicy, type: :policy do
  let(:school) { create(:school) }
  let(:other_school) { create(:school) }

  let(:course) { create(:course, school: school) }
  let(:other_course) { create(:course, school: other_school) }

  let(:batch) { create(:batch, course: course) }
  let(:other_batch) { create(:batch, course: other_course) }

  let(:admin) { create(:user, role: :admin) }
  let(:school_admin) { create(:user, role: :school_admin, school: school) }
  let(:student) { create(:user, role: :student, school: school) }
  let(:other_student) { create(:user, role: :student, school: other_school) }

  let!(:approved_enrollment) { create(:enrollment, batch: batch, student: student, status: :approved) }

  describe "Scope" do
    it { expect(BatchPolicy::Scope.new(admin, Batch).resolve).to match_array([batch, other_batch]) }
    it { expect(BatchPolicy::Scope.new(school_admin, Batch).resolve).to contain_exactly(batch) }
    it { expect(BatchPolicy::Scope.new(student, Batch).resolve).to match_array([batch, other_batch]) }
  end

  describe "#index?" do
    it { expect(BatchPolicy.new(admin, batch).index?).to be true }
    it { expect(BatchPolicy.new(student, batch).index?).to be true }
  end

  describe "#show?" do
    it { expect(BatchPolicy.new(admin, batch).show?).to be true }
    it { expect(BatchPolicy.new(student, batch).show?).to be true }
  end

  describe "#create?" do
    it { expect(BatchPolicy.new(admin, batch).create?).to be true }
    it { expect(BatchPolicy.new(school_admin, batch).create?).to be true }
    it { expect(BatchPolicy.new(student, batch).create?).to be false }
  end

  describe "#update?" do
    it { expect(BatchPolicy.new(admin, batch).update?).to be true }
    it { expect(BatchPolicy.new(school_admin, batch).update?).to be true }
    it { expect(BatchPolicy.new(school_admin, other_batch).update?).to be false }
  end

  describe "#destroy?" do
    it { expect(BatchPolicy.new(admin, batch).destroy?).to be true }
    it { expect(BatchPolicy.new(school_admin, batch).destroy?).to be true }
    it { expect(BatchPolicy.new(school_admin, other_batch).destroy?).to be false }
  end

  describe "#students?" do
    it { expect(BatchPolicy.new(admin, batch).students?).to be true }
    it { expect(BatchPolicy.new(school_admin, batch).students?).to be true }
    it { expect(BatchPolicy.new(student, batch).students?).to be true }
    it { expect(BatchPolicy.new(other_student, batch).students?).to be false }
  end
end
