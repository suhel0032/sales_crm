class AddAssignedToIdToLeads < ActiveRecord::Migration[7.1]
  def change
    add_column :leads, :assigned_to_id, :integer
  end
end
