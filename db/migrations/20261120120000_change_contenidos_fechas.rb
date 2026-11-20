Sequel.migration do
  up do
    %i[peliculas miniseries series].each do |tabla|
      alter_table(tabla) do
        add_column :fecha_hora_actualizacion, DateTime
      end

      from(tabla).update(
        fecha_hora_actualizacion: Sequel.cast(
          Sequel.function(
            :greatest,
            Sequel.function(:coalesce, :updated_on, :created_on),
            Sequel.function(:coalesce, :created_on, :updated_on)
          ),
          :timestamp
        )
      )
    end
  end

  down do
    %i[peliculas miniseries series].each do |tabla|
      alter_table(tabla) do
        drop_column :fecha_hora_actualizacion
      end
    end
  end
end
