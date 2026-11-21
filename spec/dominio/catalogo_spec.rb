require 'spec_helper'
require_relative '../../dominio/catalogo'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/serie'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/capitulo_nuevo'
require_relative '../../persistencia/repositorio_peliculas'
require_relative '../../persistencia/repositorio_capitulos'
require_relative '../../persistencia/repositorio_miniseries'
require_relative '../../persistencia/repositorio_series'
require_relative '../../proveedores/proveedor_fecha_hora_real'

describe Catalogo do
  let(:repositorio_peliculas) { instance_double(RepositorioPeliculas) }
  let(:repositorio_capitulos) { instance_double(RepositorioCapitulos) }
  let(:repositorio_miniseries) { instance_double(RepositorioMiniseries) }
  let(:repositorio_series) { instance_double(RepositorioSeries) }
  let(:proveedor_fecha) { ProveedorFechaHoraReal.new }
  let(:catalogo) do
    described_class.new(repositorio_peliculas, repositorio_capitulos,
                        repositorio_miniseries, repositorio_series, proveedor_fecha)
  end

  it 'deberia devolver el detalle de una pelicula' do
    pelicula = Pelicula.new('P1', 'Inception', 'Ficción', 2010)
    allow(repositorio_peliculas).to receive(:all).and_return([pelicula])
    allow(repositorio_miniseries).to receive(:all).and_return([])
    allow(repositorio_series).to receive(:all).and_return([])

    detalle = catalogo.detalle_contenido('P1')

    expect(detalle.titulo).to eq('Inception')
    expect(detalle.descripcion).to eq('Inception')
  end

  it 'deberia devolver el detalle de un capitulo de miniserie' do
    miniserie = Miniserie.new('MS1', 'Stranger Things', 'Drama', 2019)
    capitulo = Capitulo.new('EP2', 2)
    miniserie.agregar_capitulo(capitulo, proveedor_fecha.obtener_fecha_hora)
    allow(repositorio_peliculas).to receive(:all).and_return([])
    allow(repositorio_miniseries).to receive(:all).and_return([miniserie])
    allow(repositorio_series).to receive(:all).and_return([])

    detalle = catalogo.detalle_contenido('EP2')

    expect(detalle.titulo).to eq('Stranger Things')
    expect(detalle.capitulo).to eq(2)
    expect(detalle.descripcion).to eq('el capítulo 2 de Stranger Things')
  end

  it 'deberia devolver el detalle de un capitulo de serie' do
    serie = Serie.new('S1', 'Friends', 'Comedia', 2000)
    capitulo = Capitulo.new('EP3', 3)
    serie.agregar_capitulo(capitulo, 1, proveedor_fecha.obtener_fecha_hora)
    allow(repositorio_peliculas).to receive(:all).and_return([])
    allow(repositorio_miniseries).to receive(:all).and_return([])
    allow(repositorio_series).to receive(:all).and_return([serie])

    detalle = catalogo.detalle_contenido('EP3')

    expect(detalle.titulo).to eq('Friends')
    expect(detalle.capitulo).to eq(3)
    expect(detalle.temporada).to eq(1)
    expect(detalle.descripcion).to eq('el capítulo 3 de la temporada 1 de Friends')
  end

  it 'deberia devolver nil si el contenido no existe' do
    allow(repositorio_peliculas).to receive(:all).and_return([])
    allow(repositorio_miniseries).to receive(:all).and_return([])
    allow(repositorio_series).to receive(:all).and_return([])

    expect(catalogo.detalle_contenido('X')).to be_nil
  end

  it 'rechaza un capitulo si el titulo no coincide con la serie existente' do
    serie_existente = Serie.new('S1', 'Stranger Things', 'Ficción', 2016)
    capitulo_nuevo = CapituloNuevo.new(
      codigo_contenido: 'S1', titulo: 'Breaking Bad', genero: 'Ficción', anio: 2016,
      capitulo: Capitulo.new('EP2', 2), temporada: 1
    )
    allow(repositorio_capitulos).to receive(:buscar_por_codigo).with('EP2').and_return(nil)
    allow(repositorio_series).to receive(:buscar_por_codigo).with('S1')
                                                            .and_return(serie_existente)
    allow(repositorio_series).to receive(:save)

    expect { catalogo.agregar_capitulo_serie(capitulo_nuevo) }.to raise_error(DatoInvalidoError)
    expect(serie_existente.codigos_capitulos).not_to include('EP2')
    expect(repositorio_series).not_to have_received(:save)
  end

  it 'rechaza un capitulo si el titulo no coincide con la miniserie existente' do
    miniserie_existente = Miniserie.new('MS1', 'Chernobyl', 'Drama', 2019)
    capitulo_nuevo = CapituloNuevo.new(
      codigo_contenido: 'MS1', titulo: 'Pluribus', genero: 'Drama', anio: 2019,
      capitulo: Capitulo.new('EP2', 2)
    )
    allow(repositorio_capitulos).to receive(:buscar_por_codigo).with('EP2').and_return(nil)
    allow(repositorio_miniseries).to receive(:buscar_por_codigo).with('MS1')
                                                                .and_return(miniserie_existente)
    allow(repositorio_miniseries).to receive(:save)

    expect { catalogo.agregar_capitulo_miniserie(capitulo_nuevo) }.to raise_error(DatoInvalidoError)
    expect(miniserie_existente.capitulos).not_to have_key('EP2')
    expect(repositorio_miniseries).not_to have_received(:save)
  end

  it 'deberia devolver las 5 novedades mas recientes' do
    pelicula1 = Pelicula.new('P1', 'Inception', 'Ficción', 2010)
    pelicula2 = Pelicula.new('P2', 'The Matrix', 'Ciencia ficción', 1999)
    miniserie1 = Miniserie.new('MS1', 'Stranger Things', 'Drama', 2019)
    miniserie2 = Miniserie.new('MS2', 'Chernobyl', 'Drama', 2019)
    serie1 = Serie.new('S1', 'Friends', 'Comedia', 2000)
    serie2 = Serie.new('S2', 'Breaking Bad', 'Drama', 2008)

    allow(repositorio_peliculas).to receive(:all).and_return([pelicula1, pelicula2])
    allow(repositorio_miniseries).to receive(:all).and_return([miniserie1, miniserie2])
    allow(repositorio_series).to receive(:all).and_return([serie1, serie2])

    contenidos = [pelicula1, pelicula2, miniserie1, miniserie2, serie1, serie2]
    fecha_actual = Time.now
    contenidos.each_with_index do |contenido, index|
      allow(contenido).to receive(:fecha_hora_actualizacion).and_return(fecha_actual - (index * 60))
    end

    novedades = catalogo.obtener_novedades

    esperados = contenidos.first(5)
    esperados.each { |contenido| expect(novedades.siguiente).to eq(contenido) }
    expect(novedades.hay_siguiente?).to be(false)
  end

  describe '#buscar_por_titulo' do
    let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ficción', 2010) }
    let(:serie) { Serie.new('S1', 'Breaking Bad', 'Drama', 2008) }

    before do
      allow(repositorio_peliculas).to receive(:all).and_return([pelicula])
      allow(repositorio_miniseries).to receive(:all).and_return([])
      allow(repositorio_series).to receive(:all).and_return([serie])
    end

    it 'encuentra contenido con el titulo exacto' do
      expect(catalogo.buscar_por_titulo('Inception')).to eq(pelicula)
    end

    it 'encuentra contenido con titulo en minusculas (case-insensitive)' do
      expect(catalogo.buscar_por_titulo('inception')).to eq(pelicula)
    end

    it 'encuentra contenido con titulo en mayusculas (case-insensitive)' do
      expect(catalogo.buscar_por_titulo('BREAKING BAD')).to eq(serie)
    end

    it 'devuelve nil si el titulo no existe' do
      expect(catalogo.buscar_por_titulo('Inexistente')).to be_nil
    end

    it 'devuelve nil si el titulo es nulo o vacio' do
      expect(catalogo.buscar_por_titulo(nil)).to be_nil
      expect(catalogo.buscar_por_titulo('   ')).to be_nil
    end
  end
end
