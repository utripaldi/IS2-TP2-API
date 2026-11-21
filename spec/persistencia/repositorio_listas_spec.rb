require 'integration_helper'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/serie'
require_relative '../../dominio/lista'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_peliculas'
require_relative '../../persistencia/repositorio_series'
require_relative '../../persistencia/repositorio_listas'

describe RepositorioListas do
  let(:repositorio_usuarios) { RepositorioUsuarios.new }
  let(:repositorio_peliculas) { RepositorioPeliculas.new }
  let(:repositorio_series) { RepositorioSeries.new }
  let(:usuario) { Usuario.new('juan@test.com', 'Juan', '1001', '@juan') }
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ficción', 2010) }
  let(:serie) { Serie.new('S1', 'Breaking Bad', 'Drama', 2008) }

  let(:repositorio) { described_class.new }

  before do
    repositorio_usuarios.save(usuario)
    repositorio_peliculas.save(pelicula)
    repositorio_series.save(serie)
  end

  it 'devuelve una Lista vacia si el usuario no tiene items guardados' do
    lista = repositorio.buscar_por_usuario(usuario)

    expect(lista).to be_a(Lista)
    expect(lista.usuario.email).to eq('juan@test.com')
    expect(lista.contenidos).to be_empty
  end

  it 'guarda y recupera una Lista completa con sus objetos Contenido' do
    lista = Lista.new(usuario)
    lista.agregar(pelicula)
    lista.agregar(serie)

    repositorio.save(lista)

    lista_recuperada = repositorio.buscar_por_usuario(usuario)
    expect(lista_recuperada).to be_a(Lista)
    expect(lista_recuperada.contenidos.size).to eq(2)
    expect(lista_recuperada.contiene?(pelicula)).to be true
    expect(lista_recuperada.contiene?(serie)).to be true
  end

  it 'actualiza la lista en persistencia si se remueve un elemento' do
    lista = Lista.new(usuario, [pelicula, serie])
    repositorio.save(lista)

    lista_sin_serie = Lista.new(usuario, [pelicula])
    repositorio.save(lista_sin_serie)

    lista_recuperada = repositorio.buscar_por_usuario(usuario)
    expect(lista_recuperada.contenidos.size).to eq(1)
    expect(lista_recuperada.contiene?(pelicula)).to be true
    expect(lista_recuperada.contiene?(serie)).to be false
  end

  it 'borra todos los items guardados con delete_all' do
    lista = Lista.new(usuario, [pelicula])
    repositorio.save(lista)

    repositorio.delete_all

    expect(repositorio.buscar_por_usuario(usuario).contenidos).to be_empty
  end
end
