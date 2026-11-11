class Mensajes
  def self.registro_visualizacion(usuario, contenido, titulo = nil)
    titulo ||= contenido.titulo
    episodio = contenido.respond_to?(:numero) ? "el episodio #{contenido.numero} de" : ''

    "🎬✨ ¡Hola, #{usuario.nombre}! Acabás de ver #{episodio} #{titulo}. ¿Qué te pareció?"
  end
end
