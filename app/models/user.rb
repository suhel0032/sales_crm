class User < ApplicationRecord
  has_secure_password

  has_many :leads, foreign_key: :assigned_to_id, dependent: :nullify
  has_many :follow_ups,
           dependent: :nullify

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
end
