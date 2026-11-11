Sequel.migration do
  up do
    create_table(:visualizaciones) do
      primary_key :id
      String :email, null: false
      String :contenido, null: false
      Date :created_on
      Date :updated_on

      index :email
      index :contenido
    end
  end

  down do
    drop_table(:visualizaciones)
  end
end
