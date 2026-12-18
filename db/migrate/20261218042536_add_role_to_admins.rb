class AddRoleToAdmins < ActiveRecord::Migration[8.1]
  def change
    add_column :admins, :role, :string,
               default: "admin", null: false
  end
end