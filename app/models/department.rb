class Department < ApplicationRecord
  has_many :employees, dependent: :restrict_with_error
  validates :department_name, :description, presence: true
end
