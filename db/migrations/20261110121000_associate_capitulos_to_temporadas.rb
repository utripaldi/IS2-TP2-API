Sequel.migration do
  up do
    alter_table(:capitulos) { add_foreign_key :temporada_id, :temporadas }
    from(:miniseries).each do |miniserie|
      datos = { numero: 1, contenido_tipo: 'Miniserie', contenido_id: miniserie[:id],
                created_on: Date.today }
      temporada_id = from(:temporadas).insert(datos)
      from(:capitulos).where(miniserie_id: miniserie[:id]).update(temporada_id: temporada_id)
    end
    alter_table(:capitulos) do
      set_column_allow_null :temporada_id, false
      drop_column :miniserie_id
    end
  end

  down do
    alter_table(:capitulos) { add_foreign_key :miniserie_id, :miniseries }
    from(:temporadas).where(contenido_tipo: 'Miniserie').each do |temporada|
      from(:capitulos).where(temporada_id: temporada[:id])
                      .update(miniserie_id: temporada[:contenido_id])
    end
    alter_table(:capitulos) do
      set_column_allow_null :miniserie_id, false
      drop_column :temporada_id
    end
  end
end
