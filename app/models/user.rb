class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  belongs_to :school, optional: true
  has_many :approved_enrollments, class_name: "Enrollment",
           foreign_key: "approved_by_id", dependent: :nullify
  has_many :enrollments, foreign_key: "student_id", dependent: :destroy
  has_many :batches, through: :enrollments

  enum :role, { admin: 0, school_admin: 1, student: 2 }

  validates :email, presence: true, uniqueness: true
  validates :role, presence: true
  validate :school_admin_must_have_school
  validate :student_can_have_optional_school

  scope :school_admins, -> { where(role: :school_admin) }
  scope :students, -> { where(role: :student) }
  scope :admins, -> { where(role: :admin) }

  def admin?
    role == "admin"
  end

  def school_admin?
    role == "school_admin"
  end

  def student?
    role == "student"
  end

  private

  def school_admin_must_have_school
    if school_admin? && school_id.nil?
      errors.add(:school, "must be present for school admins")
    end
  end

  def student_can_have_optional_school
    # Students can have optional school - no validation needed
  end
end
