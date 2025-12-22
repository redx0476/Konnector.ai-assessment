class School < ApplicationRecord
  has_many :users, dependent: :nullify
  has_many :courses, dependent: :destroy
  has_many :batches, through: :courses
  has_many :school_admins, -> { where(role: :school_admin) }, class_name: "User"

  validates :name, presence: true, uniqueness: true
  validates :contact_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :contact_phone, presence: true
  validates :address, presence: true

  def to_s
    name
  end
end
