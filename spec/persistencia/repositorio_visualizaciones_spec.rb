require 'integration_helper'
require_relative '../../dominio/visualizacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/capitulo'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_peliculas'
require_relative '../../persistencia/repositorio_miniseries'
require_relative '../../persistencia/repositorio_series'
require_relative '../../persistencia/repositorio_visualizaciones'

describe RepositorioVisualizaciones do
  let(:repositorio) { RepositorioVisualizaciones.new }
  let(:repositorio_usuarios) { RepositorioUsuarios.new }
  let(:repositorio_peliculas) { RepositorioPeliculas.new }
  let(:usuario) { Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos') }
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ficción', 2010) }

  before do
    repositorio_usuarios.save(usuario)
    repositorio_peliculas.save(pelicula)
  end

  it 'deberia guardar y asignar id si la visualizacion es nueva' do
    visualizacion = Visualizacion.new(usuario, pelicula)

    repositorio.save(visualizacion)

    expect(visualizacion.id).not_to be_nil
  end

  it 'deberia recuperar todas las visualizaciones' do
    repositorio.save(Visualizacion.new(usuario, pelicula))

    expect(repositorio.all.size).to eq(1)
  end

  it 'deberia recuperar la visualizacion con su usuario y contenido' do
    visualizacion = Visualizacion.new(usuario, pelicula)
    repositorio.save(visualizacion)

    recuperada = repositorio.find(visualizacion.id)

    expect(recuperada.usuario.email).to eq('carlos@test.com')
    expect(recuperada.contenido.codigo).to eq('P1')
  end

  it 'deberia buscar una visualizacion por usuario y codigo' do
    visualizacion = Visualizacion.new(usuario, pelicula)
    repositorio.save(visualizacion)

    encontrada = repositorio.buscar_visualizacion_usuario_codigo(usuario, 'P1')

    expect(encontrada).not_to be_nil
    expect(encontrada.id).to eq(visualizacion.id)
    expect(encontrada.usuario.email).to eq('carlos@test.com')
    expect(encontrada.contenido.codigo).to eq('P1')
  end

  it 'deberia devolver nil si no encuentra la visualizacion por usuario y codigo' do
    expect(repositorio.buscar_visualizacion_usuario_codigo(usuario, 'P1')).to be_nil
  end

  it 'deberia recuperar una visualizacion de un capitulo' do
    miniserie = Miniserie.new('MS1', 'Stranger Things', 'Drama', 2019)
    capitulo = Capitulo.new('EP2', 2)
    miniserie.agregar_capitulo(capitulo)
    RepositorioMiniseries.new.save(miniserie)

    visualizacion = Visualizacion.new(usuario, capitulo)
    repositorio.save(visualizacion)

    recuperada = repositorio.find(visualizacion.id)

    expect(recuperada.contenido.codigo).to eq('EP2')
  end
end
