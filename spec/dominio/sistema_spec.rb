require 'spec_helper'
require_relative '../../dominio/sistema'
require_relative '../../dominio/usuario'
require_relative '../../dominio/errores'
require_relative '../../persistencia/repositorio_usuarios'

describe 'Sistema' do
  let(:usuario_repositorio) { instance_double(RepositorioUsuarios) }
  let(:sistema) { Sistema.new(usuario_repositorio) }

  it 'deberia crear un usuario con nombre, email, chat_id y username' do
    allow(usuario_repositorio).to receive(:save).and_return(true)

    usuario = sistema.crear_usuario('juan@mail.com', 'Juan', '123456', '@juan')

    expect(usuario.nombre).to eq('Juan')
    expect(usuario.email).to eq('juan@mail.com')
    expect(usuario.chat_id).to eq('123456')
    expect(usuario.username).to eq('@juan')
    expect(usuario_repositorio).to have_received(:save).with(usuario)
  end
end
