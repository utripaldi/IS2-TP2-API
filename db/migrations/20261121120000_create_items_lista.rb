Sequel.migration do
  up do
    create_table(:items_lista) do
      primary_key :id
      foreign_key :usuario_id, :usuarios, null: false, on_delete: :cascade
      String :codigo_contenido, null: false
      Date :created_on
      Date :updated_on

      index %i[usuario_id codigo_contenido], unique: true
    end
  end

  down do
    drop_table(:items_lista)
  end
end
