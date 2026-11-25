require_relative '../../notificacion/notificador'
require_relative '../../notificacion/presentador_notificacion_telegram'

class NotificadorMock < Notificador
  attr_reader :mensajes_enviados

  def initialize
    super()
    @mensajes_enviados = []
    @presentador = PresentadorNotificacionTelegram.new
  end

  def notificar_visualizacion(usuario, descripcion, codigo_contenido = nil)
    @mensajes_enviados << { chat_id: usuario.chat_id,
                            mensaje: @presentador.mensaje_visualizacion(usuario, descripcion),
                            codigo_contenido: codigo_contenido }
  end

  def ultimo_mensaje
    @mensajes_enviados.last
  end

  def reset
    @mensajes_enviados.clear
  end
end
