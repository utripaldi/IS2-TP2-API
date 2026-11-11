class Notificador
  def notificar_visualizacion(usuario, mensaje)
    raise NotImplementedError, 'Subclase debe implementar notificar_visualizacion'
  end
end
