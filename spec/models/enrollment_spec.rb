require "rails_helper"

RSpec.describe Enrollment, type: :model do
  let(:school)       { create(:school) }
  let(:course)       { create(:course, school: school) }
  let(:batch)        { create(:batch, course: course) }
  let(:student)      { create(:user, role: :student, school: school) }
  let(:school_admin) { create(:user, role: :school_admin, school: school) }

  subject(:enrollment) do
    build(:enrollment, batch: batch, student: student)
  end

  describe "associations" do
    it { is_expected.to belong_to(:batch) }
    it { is_expected.to belong_to(:student).class_name("User") }
    it { is_expected.to belong_to(:approved_by).class_name("User").optional }
  end

  describe "enums" do
    it do
      is_expected.to define_enum_for(:status)
        .with_values(pending: 0, approved: 1, denied: 2)
    end
  end

  describe "validations" do
    it "validates uniqueness of student scoped to batch" do
      create(:enrollment, batch: batch, student: student)

      duplicate = build(:enrollment, batch: batch, student: student)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:student_id])
        .to include("is already enrolled in this batch")
    end

    it { is_expected.to validate_presence_of(:status) }

    it do
      is_expected.to validate_numericality_of(:progress)
        .is_greater_than_or_equal_to(0)
        .is_less_than_or_equal_to(100)
        .allow_nil
    end
  end

  describe "custom validations" do
    context "student role validation" do
      it "is invalid if user is not a student" do
        non_student = create(:user, role: :admin)

        enrollment = build(:enrollment, batch: batch, student: non_student)

        expect(enrollment).not_to be_valid
        expect(enrollment.errors[:student])
          .to include("must have student role")
      end
    end

    context "batch capacity validation" do
      it "is invalid when batch is full" do
        allow(batch).to receive(:full?).and_return(true)

        enrollment = build(:enrollment, batch: batch, student: student)

        expect(enrollment).not_to be_valid
        expect(enrollment.errors[:batch])
          .to include("is full - no seats available")
      end
    end
  end

  describe "scopes" do
    let!(:pending) do
      create(:enrollment, status: :pending, batch: batch, student: student)
    end

    let!(:approved) do
      create(
        :enrollment,
        status: :approved,
        batch: batch,
        student: create(:user, role: :student, school: school)
      )
    end

    let!(:denied) do
      create(
        :enrollment,
        status: :denied,
        batch: batch,
        student: create(:user, role: :student, school: school)
      )
    end

    it "returns pending enrollments" do
      expect(Enrollment.pending).to contain_exactly(pending)
    end

    it "returns approved enrollments" do
      expect(Enrollment.approved).to contain_exactly(approved)
    end

    it "returns denied enrollments" do
      expect(Enrollment.denied).to contain_exactly(denied)
    end

    it "orders recent enrollments first" do
      expect(Enrollment.recent.first).to eq(denied)
    end
  end

  describe "after_initialize defaults" do
    it "sets request_date on new record" do
      enrollment = Enrollment.new
      expect(enrollment.request_date).to be_present
    end

    it "sets default progress to 0" do
      enrollment = Enrollment.new
      expect(enrollment.progress).to eq(0)
    end
  end

  describe "#approve!" do
    it "approves enrollment if batch is not full" do
      allow(batch).to receive(:full?).and_return(false)

      enrollment.save!

      expect(enrollment.approve!(school_admin)).to be true
      expect(enrollment.status).to eq("approved")
      expect(enrollment.approved_by).to eq(school_admin)
      expect(enrollment.approved_at).to be_present
    end

    it "returns false if batch is full" do
      # Allow creation (validation runs on create)
      allow(batch).to receive(:full?).and_return(false)

      enrollment.save!

      # Simulate batch becoming full at approval time
      allow(batch).to receive(:full?).and_return(true)

      expect(enrollment.approve!(school_admin)).to be false
    end
  end

  describe "#deny!" do
    it "denies enrollment" do
      enrollment.save!

      enrollment.deny!(school_admin)

      expect(enrollment.status).to eq("denied")
      expect(enrollment.approved_by).to eq(school_admin)
      expect(enrollment.approved_at).to be_present
    end
  end

  describe "classmate helpers" do
    let(:student_2) { create(:user, role: :student, school: school) }

    before do
      create(:enrollment, batch: batch, student: student, status: :approved)
      create(:enrollment, batch: batch, student: student_2, status: :approved)
    end

    it "#classmates excludes self" do
      enrollment = Enrollment.find_by(student: student)
      expect(enrollment.classmates).to contain_exactly(student_2)
    end

    it "#classmates_with_progress returns approved enrollments only" do
      enrollment = Enrollment.find_by(student: student)
      results = enrollment.classmates_with_progress

      expect(results.first.student).to eq(student_2)
    end
  end
end
