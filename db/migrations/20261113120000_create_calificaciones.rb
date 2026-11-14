Sequel.migration do
  up do
    create_table(:calificaciones) do
      primary_key :id
      String :email, null: false
      String :contenido, null: false
      Integer :puntaje, null: false
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:calificaciones)
  end
end
