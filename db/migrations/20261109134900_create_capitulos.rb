Sequel.migration do
  up do
    create_table(:capitulos) do
      primary_key :id
      String :codigo, unique: true, null: false
      Integer :numero, null: false
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:capitulos)
  end
end
