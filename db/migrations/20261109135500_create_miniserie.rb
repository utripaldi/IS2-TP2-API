Sequel.migration do
  up do
    create_table(:miniseries) do
      primary_key :id
      String :codigo, unique: true, null: false
      String :titulo, null: false
      String :genero, null: false
      Integer :anio, null: false
      Date :created_on
      Date :updated_on
    end
    alter_table(:capitulos) do
      add_foreign_key :miniserie_id, :miniseries, null: false
    end
  end

  down do
    alter_table(:capitulos) do
      drop_foreign_key :miniserie_id
    end
    drop_table(:miniserie)
  end
end
