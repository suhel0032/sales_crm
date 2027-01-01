class CreateFollowUps < ActiveRecord::Migration[7.1]
  def change
    create_table :follow_ups do |t|
      t.references :lead, null: false, foreign_key: true
      t.date :follow_up_date
      t.time :follow_up_time
      t.string :call_status
      t.text :remarks
      t.date :next_follow_up_date

      t.timestamps
    end
  end
end
