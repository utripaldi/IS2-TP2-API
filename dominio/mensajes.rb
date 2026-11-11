class Mensajes
  def self.registro_visualizacion_pelicula(usuario, pelicula)
    construir_mensaje(usuario, pelicula.titulo)
  end

  def self.registro_visualizacion_miniserie(usuario, miniserie, capitulo)
    contenido_visto = "el episodio #{capitulo.numero} de #{miniserie.titulo}"
    construir_mensaje(usuario, contenido_visto)
  end

  def self.registro_visualizacion_serie(usuario, serie, temporada, capitulo)
    contenido_visto = "el capítulo #{capitulo.numero} de la temporada #{temporada.numero} " \
                      "de #{serie.titulo}"
    construir_mensaje(usuario, contenido_visto)
  end

  def self.construir_mensaje(usuario, contenido_visto)
    "🎬✨ ¡Hola, #{usuario.nombre}! Acabás de ver #{contenido_visto}. ¿Qué te pareció?"
  end

  private_class_method :construir_mensaje
end
