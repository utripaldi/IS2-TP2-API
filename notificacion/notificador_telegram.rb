require 'faraday'
require 'json'
require 'semantic_logger'
require_relative '../dominio/errores'
require_relative './notificador'
require_relative './presentador_notificacion_telegram'

class NotificadorTelegram < Notificador
  def initialize(token = ENV['TELEGRAM_TOKEN'], client = nil,
                 presentador: PresentadorNotificacionTelegram.new)
    super()
    @token = token
    @client = client || Faraday.new(url: "https://api.telegram.org/bot#{@token}")
    @presentador = presentador
  end

  def notificar_visualizacion(usuario, descripcion, codigo_contenido = nil)
    return unless @token && usuario.chat_id

    payload = @presentador.payload_visualizacion(usuario, descripcion, codigo_contenido)
    logger = SemanticLogger['NotificadorTelegram']
    logger.info(
      "Enviando notificación a Telegram para chat_id #{usuario.chat_id}: #{payload[:text]}"
    )
    response = @client.post('sendMessage', payload.to_json,
                            { 'Content-Type' => 'application/json' })
    logger.info("Notificación Telegram enviada exitosamente (status #{response&.status})")
  rescue StandardError => e
    SemanticLogger['NotificadorTelegram'].error("Error al enviar notificación: #{e.message}")
    raise NotificacionFallidaError, "No se pudo enviar la notificación: #{e.message}"
  end
end
