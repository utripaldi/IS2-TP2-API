require 'spec_helper'
require_relative '../../dominio/catalogo'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/serie'
require_relative '../../dominio/capitulo'
require_relative '../../persistencia/repositorio_peliculas'
require_relative '../../persistencia/repositorio_capitulos'
require_relative '../../persistencia/repositorio_miniseries'
require_relative '../../persistencia/repositorio_series'

describe Catalogo do
  let(:repositorio_peliculas) { instance_double(RepositorioPeliculas) }
  let(:repositorio_capitulos) { instance_double(RepositorioCapitulos) }
  let(:repositorio_miniseries) { instance_double(RepositorioMiniseries) }
  let(:repositorio_series) { instance_double(RepositorioSeries) }
  let(:catalogo) do
    described_class.new(repositorio_peliculas, repositorio_capitulos,
                        repositorio_miniseries, repositorio_series)
  end

  it 'deberia devolver el detalle de una pelicula' do
    pelicula = Pelicula.new('P1', 'Inception', 'Ficción', 2010)
    allow(repositorio_peliculas).to receive(:buscar_por_codigo).with('P1').and_return(pelicula)

    detalle = catalogo.detalle_contenido('P1')

    expect(detalle.titulo).to eq('Inception')
    expect(detalle.tipo).to eq(TIPO_PELICULA)
    expect(detalle.capitulo).to be_nil
    expect(detalle.temporada).to be_nil
  end

  it 'deberia devolver el detalle de un capitulo de miniserie' do
    miniserie = Miniserie.new('MS1', 'Stranger Things', 'Drama', 2019)
    capitulo = Capitulo.new('EP2', 2)
    miniserie.agregar_capitulo(capitulo)
    allow(repositorio_peliculas).to receive(:buscar_por_codigo).with('EP2').and_return(nil)
    allow(repositorio_capitulos).to receive(:buscar_por_codigo).with('EP2').and_return(capitulo)
    allow(repositorio_miniseries).to receive(:all).and_return([miniserie])

    detalle = catalogo.detalle_contenido('EP2')

    expect(detalle.titulo).to eq('Stranger Things')
    expect(detalle.tipo).to eq(TIPO_MINISERIE)
    expect(detalle.capitulo).to eq(2)
    expect(detalle.temporada).to be_nil
  end

  it 'deberia devolver el detalle de un capitulo de serie' do
    serie = Serie.new('S1', 'Friends', 'Comedia', 2000)
    capitulo = Capitulo.new('EP3', 3)
    serie.agregar_capitulo(capitulo, 1)
    allow(repositorio_peliculas).to receive(:buscar_por_codigo).with('EP3').and_return(nil)
    allow(repositorio_capitulos).to receive(:buscar_por_codigo).with('EP3').and_return(capitulo)
    allow(repositorio_miniseries).to receive(:all).and_return([])
    allow(repositorio_series).to receive(:all).and_return([serie])

    detalle = catalogo.detalle_contenido('EP3')

    expect(detalle.titulo).to eq('Friends')
    expect(detalle.tipo).to eq(TIPO_SERIE)
    expect(detalle.capitulo).to eq(3)
    expect(detalle.temporada).to eq(1)
  end

  it 'deberia devolver nil si el contenido no existe' do
    allow(repositorio_peliculas).to receive(:buscar_por_codigo).with('X').and_return(nil)
    allow(repositorio_capitulos).to receive(:buscar_por_codigo).with('X').and_return(nil)

    expect(catalogo.detalle_contenido('X')).to be_nil
  end
end
