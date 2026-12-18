class Admin < ApplicationRecord
  has_secure_password

  validates :login_id, presence: true, uniqueness: true
  validates :password, length: { minimum: 8 }, allow_nil: true
  validates :role, inclusion: { in: %w[master admin] }

  def master?
    role == "master"
  end
end