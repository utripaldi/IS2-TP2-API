require 'spec_helper'
require_relative '../../dominio/usuario'
require_relative '../../dominio/errores'

describe 'Usuario' do
  it 'deberia crear un usuario con nombre, email, chat_id y username' do
    usuario = Usuario.new('juan@mail.com', 'Juan', '123456', '@juan')
    expect(usuario.nombre).to eq('Juan')
    expect(usuario.email).to eq('juan@mail.com')
    expect(usuario.chat_id).to eq('123456')
    expect(usuario.username).to eq('@juan')
  end

  it 'deberia lanzar un error si el nombre es nulo' do
    expect do
      Usuario.new('juan@mail.com', nil, '123456', '@juan')
    end.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar un error si el chat_id es nulo' do
    expect { Usuario.new('juan@mail.com', 'Juan', nil, '@juan') }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar un error si el username es nulo' do
    expect { Usuario.new('juan@mail.com', 'Juan', '123456', nil) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar un error si el email es nulo' do
    expect { Usuario.new(nil, 'Juan', '123456', '@juan') }.to raise_error(EmailInvalidoError)
  end

  it 'deberia lanzar un error si el email no tiene formato valido' do
    expect do
      Usuario.new('email_invalido', 'Juan', '123456', '@juan')
    end.to raise_error(EmailInvalidoError)
    expect do
      Usuario.new('email_invalido@mail', 'Juan', '123456', '@juan')
    end.to raise_error(EmailInvalidoError)
    expect do
      Usuario.new('email_invalido.mail.com', 'Juan', '123456',
                  '@juan')
    end.to raise_error(EmailInvalidoError)
  end
end
