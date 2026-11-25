class MapeadorCatalogo
  def self.peliculas(peliculas)
    peliculas.map do |pelicula|
      datos_basicos(pelicula)
    end
  end

  def self.miniseries(miniseries)
    miniseries.map do |miniserie|
      datos_basicos(miniserie).merge(
        capitulos: capitulos(miniserie.capitulos)
      )
    end
  end

  def self.series(series)
    series.map do |serie|
      datos_basicos(serie).merge(
        temporadas: temporadas(serie.temporadas)
      )
    end
  end

  private_class_method def self.datos_basicos(contenido)
    {
      codigo: contenido.codigo,
      titulo: contenido.titulo,
      genero: contenido.genero,
      anio: contenido.anio
    }
  end

  private_class_method def self.capitulos(capitulos)
    capitulos.values.map do |capitulo|
      { numero: capitulo.numero, codigo: capitulo.codigo }
    end
  end

  private_class_method def self.temporadas(temporadas)
    temporadas.values.map do |temporada|
      {
        numero: temporada.numero,
        capitulos: capitulos(temporada.capitulos)
      }
    end
  end
end
