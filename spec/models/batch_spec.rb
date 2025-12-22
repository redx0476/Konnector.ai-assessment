require "rails_helper"

RSpec.describe Batch, type: :model do
  let(:school) { create(:school) }
  let(:course) { create(:course, school: school) }

  subject(:batch) do
    build(
      :batch,
      course: course,
      name: "Batch A",
      start_date: Date.today,
      end_date: Date.today + 30.days,
      max_students: 2
    )
  end

  describe "associations" do
    it { is_expected.to belong_to(:course) }
    it { is_expected.to have_one(:school).through(:course) }
    it { is_expected.to have_many(:enrollments).dependent(:destroy) }
    it { is_expected.to have_many(:students).through(:enrollments) }

    it "has many approved_students through enrollments" do
      expect(described_class.reflect_on_association(:approved_students).macro)
        .to eq(:has_many)
    end

    it "has many pending_enrollments" do
      expect(described_class.reflect_on_association(:pending_enrollments).macro)
        .to eq(:has_many)
    end
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:start_date) }
    it { is_expected.to validate_presence_of(:end_date) }

    it do
      is_expected.to validate_presence_of(:max_students)
    end

    it do
      is_expected.to validate_numericality_of(:max_students)
        .is_greater_than(0)
    end

    it "validates uniqueness of name scoped to course" do
      create(:batch, course: course, name: "Batch A")

      duplicate = build(:batch, course: course, name: "Batch A")

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name])
        .to include("already exists in this course")
    end
  end

  describe "custom validations" do
    it "is invalid if end_date is before or equal to start_date" do
      batch = build(
        :batch,
        course: course,
        start_date: Date.today,
        end_date: Date.today
      )

      expect(batch).not_to be_valid
      expect(batch.errors[:end_date]).to include("must be after start date")
    end

    it "prevents reducing max_students below approved students on update" do
      batch.save!

      create(:enrollment, batch: batch, status: :approved)
      create(:enrollment, batch: batch, status: :approved)

      batch.max_students = 1

      expect(batch).not_to be_valid
      expect(batch.errors[:max_students])
        .to include("cannot be less than current enrolled students (2)")
    end
  end

  describe "scopes" do
    let!(:active_batch) do
      create(
        :batch,
        course: course,
        start_date: Date.today - 1.day,
        end_date: Date.today + 1.day
      )
    end

    let!(:upcoming_batch) do
      create(
        :batch,
        course: course,
        start_date: Date.today + 5.days,
        end_date: Date.today + 20.days
      )
    end

    let!(:past_batch) do
      create(
        :batch,
        course: course,
        start_date: Date.today - 20.days,
        end_date: Date.today - 5.days
      )
    end

    it "returns active batches" do
      expect(Batch.active).to contain_exactly(active_batch)
    end

    it "returns upcoming batches" do
      expect(Batch.upcoming).to contain_exactly(upcoming_batch)
    end

    it "returns past batches" do
      expect(Batch.past).to contain_exactly(past_batch)
    end
  end

  describe "instance methods" do
    describe "#active?" do
      it "returns true when current date is within range" do
        expect(batch.active?).to be true
      end
    end

    describe "#seats_available" do
      it "returns remaining seats" do
        batch.save!
        create(:enrollment, batch: batch, status: :approved)

        expect(batch.seats_available).to eq(1)
      end
    end

    describe "#full?" do
      it "returns true when no seats are available" do
        batch.save!
        create(:enrollment, batch: batch, status: :approved)
        create(:enrollment, batch: batch, status: :approved)

        expect(batch.full?).to be true
      end

      it "returns false when seats are available" do
        expect(batch.full?).to be false
      end
    end

    describe "#to_s" do
      it "returns batch name" do
        expect(batch.to_s).to eq("Batch A")
      end
    end
  end
end
