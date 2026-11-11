require 'faraday'
require 'json'
require_relative './notificador'

class NotificadorTelegram < Notificador
  def initialize(token = ENV['TELEGRAM_TOKEN'], client = nil)
    super()
    @token = token
    @client = client || Faraday.new(url: "https://api.telegram.org/bot#{@token}")
  end

  def notificar_visualizacion(usuario, mensaje)
    return unless @token && usuario.chat_id

    @client.post('sendMessage', {
      chat_id: usuario.chat_id,
      text: mensaje
    }.to_json, { 'Content-Type' => 'application/json' })
  rescue StandardError => e
    SemanticLogger['NotificadorTelegram'].error("Error al enviar notificación: #{e.message}")
  end
end
