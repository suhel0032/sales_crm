class FollowUp < ApplicationRecord
  belongs_to :lead

  validates :follow_up_date, presence: true
end