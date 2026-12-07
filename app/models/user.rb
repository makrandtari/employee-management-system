class User < ApplicationRecord
  devise :database_authenticatable,
         :recoverable,
         :rememberable,
         :validatable

  belongs_to :employee, optional: true
  validates :email, presence: true, uniqueness: true
  validates :name, presence: true
  validates :role, inclusion: { in: %w[admin employee] }

  validates :password,
            format: { with: /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).+\z/,
                      message: "must include 1 uppercase, 1 lowercase, 1 number, and 1 special character" },
            if: :password_required?

  before_update :clear_must_change_password_on_reset

  private

  def clear_must_change_password_on_reset
    if will_save_change_to_encrypted_password? && will_save_change_to_reset_password_token?(to: nil)
      self.must_change_password = false
    end
  end
end
