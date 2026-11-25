require 'spec_helper'
require_relative '../../dominio/errores'
require_relative '../../dominio/usuario'
require_relative '../../notificacion/notificador_telegram'
require_relative '../../notificacion/presentador_notificacion_telegram'

describe NotificadorTelegram do
  let(:usuario) { Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos') }
  let(:client) { instance_double(Faraday::Connection) }
  let(:presentador) { instance_double(PresentadorNotificacionTelegram) }
  let(:notificador) do
    described_class.new('token', client, presentador: presentador)
  end

  it 'delega la presentación y envía el payload armado' do
    payload = { chat_id: '123456', text: 'mensaje' }
    allow(presentador).to receive(:payload_visualizacion)
      .with(usuario, 'Inception', 'P1').and_return(payload)
    expect(client).to receive(:post)
      .with('sendMessage', payload.to_json, { 'Content-Type' => 'application/json' })

    notificador.notificar_visualizacion(usuario, 'Inception', 'P1')
  end

  it 'propaga un error de notificación cuando falla el envío' do
    allow(presentador).to receive(:payload_visualizacion).and_return({ chat_id: '1', text: 'x' })
    allow(client).to receive(:post).and_raise(StandardError.new('sin conexión'))

    expect do
      notificador.notificar_visualizacion(usuario, 'Inception')
    end.to raise_error(NotificacionFallidaError, /sin conexión/)
  end

  it 'no envía si el usuario no tiene chat_id' do
    usuario_sin_chat = instance_double(Usuario, chat_id: nil)
    expect(client).not_to receive(:post)

    notificador.notificar_visualizacion(usuario_sin_chat, 'Inception')
  end
end
