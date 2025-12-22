require "rails_helper"

RSpec.describe EnrollmentPolicy, type: :policy do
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

  let!(:enrollment) { create(:enrollment, batch: batch, student: student) }
  let!(:other_enrollment) { create(:enrollment, batch: other_batch, student: other_student) }

  describe "Scope" do
    it "admin sees all enrollments" do
      scope = EnrollmentPolicy::Scope.new(admin, Enrollment).resolve
      expect(scope).to match_array([enrollment, other_enrollment])
    end

    it "school_admin sees enrollments from own school" do
      scope = EnrollmentPolicy::Scope.new(school_admin, Enrollment).resolve
      expect(scope).to contain_exactly(enrollment)
    end

    it "student sees own enrollments" do
      scope = EnrollmentPolicy::Scope.new(student, Enrollment).resolve
      expect(scope).to contain_exactly(enrollment)
    end
  end

  describe "#index?" do
    it { expect(EnrollmentPolicy.new(admin, enrollment).index?).to be true }
    it { expect(EnrollmentPolicy.new(school_admin, enrollment).index?).to be true }
    it { expect(EnrollmentPolicy.new(student, enrollment).index?).to be true }
  end

  describe "#show?" do
    it { expect(EnrollmentPolicy.new(admin, enrollment).show?).to be true }
    it { expect(EnrollmentPolicy.new(school_admin, enrollment).show?).to be true }
    it { expect(EnrollmentPolicy.new(school_admin, other_enrollment).show?).to be false }
    it { expect(EnrollmentPolicy.new(student, enrollment).show?).to be true }
    it { expect(EnrollmentPolicy.new(student, other_enrollment).show?).to be false }
  end

  describe "#create?" do
    it { expect(EnrollmentPolicy.new(student, enrollment).create?).to be true }
    it { expect(EnrollmentPolicy.new(admin, enrollment).create?).to be false }
    it { expect(EnrollmentPolicy.new(school_admin, enrollment).create?).to be false }
  end

  describe "#approve?" do
    it { expect(EnrollmentPolicy.new(admin, enrollment).approve?).to be true }
    it { expect(EnrollmentPolicy.new(school_admin, enrollment).approve?).to be true }
    it { expect(EnrollmentPolicy.new(school_admin, other_enrollment).approve?).to be false }
    it { expect(EnrollmentPolicy.new(student, enrollment).approve?).to be false }
  end

  describe "#deny?" do
    it { expect(EnrollmentPolicy.new(admin, enrollment).deny?).to be true }
    it { expect(EnrollmentPolicy.new(school_admin, enrollment).deny?).to be true }
    it { expect(EnrollmentPolicy.new(school_admin, other_enrollment).deny?).to be false }
    it { expect(EnrollmentPolicy.new(student, enrollment).deny?).to be false }
  end

  describe "#update_progress?" do
    it { expect(EnrollmentPolicy.new(admin, enrollment).update_progress?).to be true }
    it { expect(EnrollmentPolicy.new(school_admin, enrollment).update_progress?).to be true }
    it { expect(EnrollmentPolicy.new(school_admin, other_enrollment).update_progress?).to be false }
    it { expect(EnrollmentPolicy.new(student, enrollment).update_progress?).to be true }
    it { expect(EnrollmentPolicy.new(student, other_enrollment).update_progress?).to be false }
  end
end
