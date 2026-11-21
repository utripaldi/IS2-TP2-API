require 'integration_helper'
require_relative '../../proveedores/proveedor_fecha_hora_real'
require_relative '../../dominio/calificacion'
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
require_relative '../../persistencia/repositorio_calificaciones'

describe RepositorioCalificaciones do
  let(:proveedor_fecha) { ProveedorFechaHoraReal.new }
  let(:repositorio) { RepositorioCalificaciones.new }
  let(:repositorio_usuarios) { RepositorioUsuarios.new }
  let(:repositorio_peliculas) { RepositorioPeliculas.new }
  let(:repositorio_visualizaciones) { RepositorioVisualizaciones.new }
  let(:usuario) { Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos') }
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ficción', 2010) }
  let(:visualizacion) { Visualizacion.new(usuario, pelicula) }

  before do
    RepositorioCalificaciones.new.delete_all
    repositorio_usuarios.save(usuario)
    repositorio_peliculas.save(pelicula)
    repositorio_visualizaciones.save(visualizacion)
  end

  it 'deberia guardar y asignar id si la calificacion es nueva' do
    calificacion = Calificacion.new(visualizacion, 5)

    repositorio.save(calificacion)

    expect(calificacion.id).not_to be_nil
  end

  it 'deberia recuperar todas las calificaciones' do
    repositorio.save(Calificacion.new(visualizacion, 5))

    expect(repositorio.all.size).to eq(1)
  end

  it 'deberia recuperar la calificacion con su visualizacion y puntaje' do
    calificacion = Calificacion.new(visualizacion, 5)
    repositorio.save(calificacion)

    recuperada = repositorio.find(calificacion.id)

    expect(recuperada.visualizacion.usuario.email).to eq('carlos@test.com')
    expect(recuperada.visualizacion.contenido.codigo).to eq('P1')
    expect(recuperada.puntaje).to eq(5)
  end

  it 'deberia buscar una calificacion por visualizacion' do
    calificacion = Calificacion.new(visualizacion, 4)
    repositorio.save(calificacion)

    encontrada = repositorio.buscar_por_visualizacion(visualizacion)

    expect(encontrada).not_to be_nil
    expect(encontrada.id).to eq(calificacion.id)
    expect(encontrada.puntaje).to eq(4)
  end

  it 'deberia devolver nil si no encuentra una calificacion por visualizacion' do
    expect(repositorio.buscar_por_visualizacion(visualizacion)).to be_nil
  end

  it 'deberia recuperar una calificacion de un capitulo' do
    miniserie = Miniserie.new('MS1', 'Stranger Things', 'Drama', 2019)
    capitulo = Capitulo.new('EP2', 2)
    miniserie.agregar_capitulo(capitulo, proveedor_fecha.obtener_fecha_hora)
    RepositorioMiniseries.new.save(miniserie)

    visualizacion_capitulo = Visualizacion.new(usuario, capitulo)
    repositorio_visualizaciones.save(visualizacion_capitulo)

    calificacion = Calificacion.new(visualizacion_capitulo, 3)
    repositorio.save(calificacion)

    recuperada = repositorio.find(calificacion.id)

    expect(recuperada.visualizacion.contenido.codigo).to eq('EP2')
    expect(recuperada.puntaje).to eq(3)
  end

  it 'deberia buscar calificaciones de una lista de visualizaciones' do
    pelicula2 = Pelicula.new('P2', 'Matrix', 'Ficción', 1999)
    repositorio_peliculas.save(pelicula2)
    vis2 = Visualizacion.new(usuario, pelicula2)
    repositorio_visualizaciones.save(vis2)

    cal1 = Calificacion.new(visualizacion, 5)
    cal2 = Calificacion.new(vis2, 4)
    repositorio.save(cal1)
    repositorio.save(cal2)

    encontradas = repositorio.buscar_por_visualizaciones([visualizacion, vis2])
    expect(encontradas.size).to eq(2)
    puntajes = encontradas.map(&:puntaje)
    expect(puntajes).to contain_exactly(5, 4)
  end
end
