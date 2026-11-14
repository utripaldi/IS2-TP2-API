Sequel.migration do
  up do
    create_table(:calificaciones) do
      primary_key :id
      foreign_key :visualizacion_id, :visualizaciones, null: false, on_delete: :cascade
      Integer :puntaje, null: false
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:calificaciones)
  end
end
