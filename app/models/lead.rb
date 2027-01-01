class Lead < ApplicationRecord
  belongs_to :assigned_to,
             class_name: "User",
             optional: true

  has_many :follow_ups, dependent: :destroy


 STATUSES = [
  "New",
  "Contacted",
  "Interested",
  "Call Back",
  "Follow-up",
  "Converted",
  "Not Interested"
].freeze
end
