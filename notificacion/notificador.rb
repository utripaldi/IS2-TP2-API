class Notificador
  def notificar_visualizacion(_usuario, _mensaje, _codigo_contenido = nil)
    raise NotImplementedError, 'Subclase debe implementar notificar_visualizacion'
  end
end
