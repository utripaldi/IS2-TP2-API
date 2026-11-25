require 'spec_helper'
require_relative '../../dominio/usuario'
require_relative '../../notificacion/presentador_notificacion_telegram'

describe PresentadorNotificacionTelegram do
  let(:usuario) { Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos') }
  let(:presentador) { described_class.new }

  describe '#payload_visualizacion' do
    it 'incluye el mensaje y el teclado cuando hay código de contenido' do
      payload = presentador.payload_visualizacion(usuario, 'Inception', 'P1')

      expect(payload[:chat_id]).to eq('123456')
      expect(payload[:text]).to eq(
        '🎬✨ ¡Hola, Carlos! Acabás de ver Inception. ¿Qué te pareció?'
      )
      expect(payload[:reply_markup][:inline_keyboard].first.size).to eq(5)
    end

    it 'omite el teclado cuando no hay código de contenido' do
      payload = presentador.payload_visualizacion(usuario, 'Inception')

      expect(payload).not_to have_key(:reply_markup)
    end
  end

  describe '#teclado_calificacion' do
    it 'arma un botón por puntaje con el callback correspondiente' do
      botones = presentador.teclado_calificacion('P1')[:inline_keyboard].first

      expect(botones.first).to eq(text: '1⭐', callback_data: 'calificar:P1:1')
      expect(botones.last).to eq(text: '5⭐', callback_data: 'calificar:P1:5')
    end
  end
end
