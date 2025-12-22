class Enrollment < ApplicationRecord
  belongs_to :batch
  belongs_to :student, class_name: "User"
  belongs_to :approved_by, class_name: "User", optional: true

  enum :status, { pending: 0, approved: 1, denied: 2 }

  validates :student_id, uniqueness: { scope: :batch_id,
    message: "is already enrolled in this batch" }
  validates :status, presence: true
  validates :progress, numericality: {
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 100,
    allow_nil: true
  }
  validate :student_role_validation
  validate :batch_not_full, on: :create

  scope :pending, -> { where(status: :pending) }
  scope :approved, -> { where(status: :approved) }
  scope :denied, -> { where(status: :denied) }
  scope :recent, -> { order(created_at: :desc) }

  after_initialize :set_defaults

  def approve!(approver)
    return false if batch.full?

    update(
      status: :approved,
      approved_by: approver,
      approved_at: Time.current
    )
  end

  def deny!(approver)
    update(
      status: :denied,
      approved_by: approver,
      approved_at: Time.current
    )
  end

  def classmates
    batch.approved_students.where.not(id: student_id)
  end

  def classmates_with_progress
    batch.enrollments.approved.where.not(student_id: student_id).includes(:student)
  end

  private

  def set_defaults
    self.request_date ||= Time.current if new_record?
    self.progress ||= 0 if new_record?
  end

  def student_role_validation
    if student.present? && !student.student?
      errors.add(:student, "must have student role")
    end
  end

  def batch_not_full
    if batch.present? && batch.full?
      errors.add(:batch, "is full - no seats available")
    end
  end
end
