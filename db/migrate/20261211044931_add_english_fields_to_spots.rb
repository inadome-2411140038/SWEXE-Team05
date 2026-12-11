class AddEnglishFieldsToSpots < ActiveRecord::Migration[8.1]
  def change
    add_column :spots, :name_en, :string
    add_column :spots, :description_en, :text
  end
end
