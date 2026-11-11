Sequel.migration do
  up do
    create_table(:temporadas) do
      primary_key :id
      Integer :numero, null: false
      String :contenido_tipo, null: false
      Integer :contenido_id, null: false
      Date :created_on
      Date :updated_on

      unique %i[contenido_tipo contenido_id numero]
    end
  end

  down do
    drop_table(:temporadas)
  end
end
