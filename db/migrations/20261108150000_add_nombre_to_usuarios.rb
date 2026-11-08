Sequel.migration do
  up do
    alter_table(:usuarios) do
      add_column :nombre, String
      add_column :chat_id, String
      add_column :username, String
    end
  end

  down do
    alter_table(:usuarios) do
      drop_column :username
      drop_column :chat_id
      drop_column :nombre
    end
  end
end
