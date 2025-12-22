class Course < ApplicationRecord
  belongs_to :school
  has_many :batches, dependent: :destroy
  has_many :enrollments, through: :batches

  validates :name, presence: true
  validates :duration_weeks, presence: true, numericality: { greater_than: 0 }
  validates :name, uniqueness: { scope: :school_id, message: "already exists in this school" }

  def to_s
    name
  end
end
