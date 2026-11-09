Sequel.migration do
  up do
    create_table(:peliculas) do
      primary_key :id
      String :codigo, unique: true, null: false
      String :titulo, null: false
      String :genero, null: false
      Integer :anio, null: false
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:peliculas)
  end
end
