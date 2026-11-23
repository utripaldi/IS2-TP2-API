class MapeadorLista
  GRUPOS_POR_TIPO = {
    pelicula: :peliculas,
    serie: :series,
    miniserie: :miniseries
  }.freeze

  def self.to_json(lista)
    lista.contenidos
         .sort_by { |contenido| contenido.titulo.downcase }
         .each_with_object(grupos_vacios) do |contenido, grupos|
      grupo = GRUPOS_POR_TIPO.fetch(contenido.tipo)
      grupos[grupo] << mapear_contenido(contenido)
    end
  end

  private_class_method def self.grupos_vacios
    { peliculas: [], series: [], miniseries: [] }
  end

  private_class_method def self.mapear_contenido(contenido)
    {
      titulo: contenido.titulo,
      genero: contenido.genero,
      anio: contenido.anio
    }
  end
end
