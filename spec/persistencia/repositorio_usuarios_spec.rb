require 'integration_helper'
require_relative '../../dominio/usuario'
require_relative '../../persistencia/repositorio_usuarios'

describe 'RepositorioUsuarios', :integration do
  it 'deberia guardar y asignar id si el usuario es nuevo' do
    juan = Usuario.new('juan@test.com', 'juan', '123456', '@juan')
    RepositorioUsuarios.new.save(juan)
    expect(juan.id).not_to be_nil
  end

  it 'deberia recuperar todos' do
    repositorio = RepositorioUsuarios.new
    cantidad_de_usuarios_iniciales = repositorio.all.size
    juan = Usuario.new('juan@test.com', 'juan', '123456', '@juan')
    repositorio.save(juan)
    expect(repositorio.all.size).to be(cantidad_de_usuarios_iniciales + 1)
  end

  it 'deberia encontrar un usuario por email' do
    repositorio = RepositorioUsuarios.new
    juan = Usuario.new('juan@test.com', 'Juan', '123456', '@juan')
    repositorio.save(juan)

    encontrado = repositorio.buscar_por_email('juan@test.com')

    expect(encontrado).not_to be_nil
    expect(encontrado.id).to eq(juan.id)
    expect(encontrado.email).to eq('juan@test.com')
    expect(encontrado.nombre).to eq('Juan')
    expect(encontrado.chat_id).to eq('123456')
    expect(encontrado.username).to eq('@juan')
  end

  it 'deberia encontrar un usuario por chat_id' do
    repositorio = RepositorioUsuarios.new
    juan = Usuario.new('juan_chat@test.com', 'Juan', '987654', '@juan')
    repositorio.save(juan)

    encontrado = repositorio.buscar_por_chat_id('987654')

    expect(encontrado).not_to be_nil
    expect(encontrado.id).to eq(juan.id)
    expect(encontrado.email).to eq('juan_chat@test.com')
    expect(encontrado.chat_id).to eq('987654')
  end

  it 'deberia devolver nil si no encuentra un usuario por chat_id' do
    repositorio = RepositorioUsuarios.new
    encontrado = repositorio.buscar_por_chat_id('chat_id_inexistente')

    expect(encontrado).to be_nil
  end
end
