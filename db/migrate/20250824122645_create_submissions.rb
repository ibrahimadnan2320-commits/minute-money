class CreateSubmissions < ActiveRecord::Migration[8.0]
  def change
    create_table :submissions do |t|
      t.string :email_address
      t.text :email_content
      t.string :reference_id

      t.timestamps
    end
  end
end
