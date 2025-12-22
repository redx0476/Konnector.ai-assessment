class Batch < ApplicationRecord
  belongs_to :course
  has_one :school, through: :course
  has_many :enrollments, dependent: :destroy
  has_many :students, through: :enrollments, source: :student
  has_many :approved_students, -> { where(enrollments: { status: :approved }) },
           through: :enrollments, source: :student
  has_many :pending_enrollments, -> { where(status: :pending) }, class_name: "Enrollment"

  validates :name, presence: true
  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :max_students, presence: true, numericality: { greater_than: 0 }
  validates :name, uniqueness: { scope: :course_id, message: "already exists in this course" }
  validate :end_date_after_start_date
  validate :not_exceeding_max_students, on: :update

  scope :active, -> { where("start_date <= ? AND end_date >= ?", Date.today, Date.today) }
  scope :upcoming, -> { where("start_date > ?", Date.today) }
  scope :past, -> { where("end_date < ?", Date.today) }

  def active?
    start_date <= Date.today && end_date >= Date.today
  end

  def seats_available
    max_students - approved_students.count
  end

  def full?
    seats_available <= 0
  end

  def to_s
    name
  end

  private

  def end_date_after_start_date
    if end_date.present? && start_date.present? && end_date <= start_date
      errors.add(:end_date, "must be after start date")
    end
  end

  def not_exceeding_max_students
    if persisted? && approved_students.count > max_students
      errors.add(:max_students, "cannot be less than current enrolled students (#{approved_students.count})")
    end
  end
end
