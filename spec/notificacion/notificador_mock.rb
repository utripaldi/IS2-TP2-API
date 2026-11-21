require_relative '../../notificacion/notificador'

class NotificadorMock < Notificador
  attr_reader :mensajes_enviados

  def initialize
    super()
    @mensajes_enviados = []
  end

  def notificar_visualizacion(usuario, descripcion, codigo_contenido = nil)
    @mensajes_enviados << { chat_id: usuario.chat_id,
                            mensaje: mensaje_visualizacion(usuario, descripcion),
                            codigo_contenido: codigo_contenido }
  end

  def ultimo_mensaje
    @mensajes_enviados.last
  end

  def reset
    @mensajes_enviados.clear
  end
end
