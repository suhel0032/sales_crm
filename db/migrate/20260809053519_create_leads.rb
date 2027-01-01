class CreateLeads < ActiveRecord::Migration[7.1]
  def change
    create_table :leads do |t|
      t.string :name
      t.string :mobile
      t.string :email
      t.string :product
      t.string :source
      t.string :status
      t.string :detaile
      t.string :assigned_to

      t.timestamps
    end
  end
end
