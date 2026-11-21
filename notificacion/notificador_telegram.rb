require 'faraday'
require 'json'
require_relative './notificador'

class NotificadorTelegram < Notificador
  PUNTAJES = [1, 2, 3, 4, 5].freeze

  def initialize(token = ENV['TELEGRAM_TOKEN'], client = nil)
    super()
    @token = token
    @client = client || Faraday.new(url: "https://api.telegram.org/bot#{@token}")
  end

  def notificar_visualizacion(usuario, descripcion, codigo_contenido = nil)
    return unless @token && usuario.chat_id

    mensaje = mensaje_visualizacion(usuario, descripcion)
    payload = { chat_id: usuario.chat_id, text: mensaje }
    payload[:reply_markup] = teclado_calificacion(codigo_contenido) if codigo_contenido

    logger = SemanticLogger['NotificadorTelegram']
    logger.info("Enviando notificación a Telegram para chat_id #{usuario.chat_id}: #{mensaje}")
    response = @client.post('sendMessage', payload.to_json, { 'Content-Type' => 'application/json' })
    logger.info("Notificación Telegram enviada exitosamente (status #{response&.status})")
  rescue StandardError => e
    SemanticLogger['NotificadorTelegram'].error("Error al enviar notificación: #{e.message}")
  end

  private

  def teclado_calificacion(codigo_contenido)
    botones = PUNTAJES.map do |puntaje|
      {
        text: "#{puntaje}⭐",
        callback_data: "calificar:#{codigo_contenido}:#{puntaje}"
      }
    end
    { inline_keyboard: [botones] }
  end
end
