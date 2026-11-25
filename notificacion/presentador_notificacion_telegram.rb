class PresentadorNotificacionTelegram
  PUNTAJES = [1, 2, 3, 4, 5].freeze

  def payload_visualizacion(usuario, descripcion, codigo_contenido = nil)
    payload = { chat_id: usuario.chat_id, text: mensaje_visualizacion(usuario, descripcion) }
    payload[:reply_markup] = teclado_calificacion(codigo_contenido) if codigo_contenido
    payload
  end

  def mensaje_visualizacion(usuario, descripcion)
    "🎬✨ ¡Hola, #{usuario.nombre}! Acabás de ver #{descripcion}. ¿Qué te pareció?"
  end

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
