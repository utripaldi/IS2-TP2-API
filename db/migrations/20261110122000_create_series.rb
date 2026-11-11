Sequel.migration do
  up do
    create_table(:series) do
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
    temporadas_series = from(:temporadas).where(
      contenido_tipo: 'Serie',
      contenido_id: from(:series).select(:id)
    )

    from(:capitulos)
      .where(temporada_id: temporadas_series.select(:id))
      .delete

    temporadas_series.delete
    drop_table(:series)
  end
end
