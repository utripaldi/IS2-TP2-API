Sequel.migration do
  up do
    alter_table(:peliculas) do
      set_column_type :created_on, DateTime
    end
  end

  down do
    alter_table(:peliculas) do
      set_column_type :created_on, Date
    end
  end
end
