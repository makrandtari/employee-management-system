class Employee < ApplicationRecord
  belongs_to :department
  has_one :user, dependent: :destroy
  has_one_attached :profile_image

  validates :profile_image, presence: true
  validates :name, presence: true
  validates :email, presence: true, uniqueness: true

  validates :phone,
    presence: true,
    format: { with: /\A[0-9]{10}\z/, message: "must be exactly 10 digits" }
  validates :designation, presence: true
  validates :department_id, presence: true

  def self.search(query)
    if query.present?
      where("name LIKE ?", "%#{sanitize_sql_like(query)}%")
    else
      all
    end
  end
end
