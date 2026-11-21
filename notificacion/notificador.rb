class Notificador
  def notificar_visualizacion(_usuario, _descripcion, _codigo_contenido = nil)
    raise NotImplementedError, 'Subclase debe implementar notificar_visualizacion'
  end

  protected

  def mensaje_visualizacion(usuario, descripcion)
    "🎬✨ ¡Hola, #{usuario.nombre}! Acabás de ver #{descripcion}. ¿Qué te pareció?"
  end
end
