require 'integration_helper'
require_relative '../../dominio/calificacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/capitulo'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_peliculas'
require_relative '../../persistencia/repositorio_miniseries'
require_relative '../../persistencia/repositorio_series'
require_relative '../../persistencia/repositorio_visualizaciones'
require_relative '../../persistencia/repositorio_calificaciones'

describe RepositorioCalificaciones do
  let(:repositorio) { RepositorioCalificaciones.new }
  let(:repositorio_usuarios) { RepositorioUsuarios.new }
  let(:repositorio_peliculas) { RepositorioPeliculas.new }
  let(:usuario) { Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos') }
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ficción', 2010) }

  before do
    RepositorioCalificaciones.new.delete_all
    repositorio_usuarios.save(usuario)
    repositorio_peliculas.save(pelicula)
  end

  it 'deberia guardar y asignar id si la calificacion es nueva' do
    calificacion = Calificacion.new(usuario, pelicula, 5)

    repositorio.save(calificacion)

    expect(calificacion.id).not_to be_nil
  end

  it 'deberia recuperar todas las calificaciones' do
    repositorio.save(Calificacion.new(usuario, pelicula, 5))

    expect(repositorio.all.size).to eq(1)
  end

  it 'deberia recuperar la calificacion con su usuario, contenido y puntaje' do
    calificacion = Calificacion.new(usuario, pelicula, 5)
    repositorio.save(calificacion)

    recuperada = repositorio.find(calificacion.id)

    expect(recuperada.usuario.email).to eq('carlos@test.com')
    expect(recuperada.contenido.codigo).to eq('P1')
    expect(recuperada.puntaje).to eq(5)
  end

  it 'deberia recuperar una calificacion de un capitulo' do
    miniserie = Miniserie.new('MS1', 'Stranger Things', 'Drama', 2019)
    capitulo = Capitulo.new('EP2', 2)
    miniserie.agregar_capitulo(capitulo)
    RepositorioMiniseries.new.save(miniserie)

    calificacion = Calificacion.new(usuario, capitulo, 3)
    repositorio.save(calificacion)

    recuperada = repositorio.find(calificacion.id)

    expect(recuperada.contenido.codigo).to eq('EP2')
    expect(recuperada.puntaje).to eq(3)
  end
end
