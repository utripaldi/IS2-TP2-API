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

  it 'deberia devolver el titulo de una pelicula' do
    pelicula = Pelicula.new('P1', 'Inception', 'Ficción', 2010)
    allow(repositorio_peliculas).to receive(:buscar_por_codigo).with('P1').and_return(pelicula)

    expect(catalogo.titulo_contenido('P1')).to eq('Inception')
  end

  it 'deberia devolver el titulo de la miniserie de un capitulo' do
    miniserie = Miniserie.new('MS1', 'Stranger Things', 'Drama', 2019)
    capitulo = Capitulo.new('EP2', 2)
    miniserie.agregar_capitulo(capitulo)
    allow(repositorio_peliculas).to receive(:buscar_por_codigo).with('EP2').and_return(nil)
    allow(repositorio_capitulos).to receive(:buscar_por_codigo).with('EP2').and_return(capitulo)
    allow(repositorio_miniseries).to receive(:all).and_return([miniserie])

    expect(catalogo.titulo_contenido('EP2')).to eq('Stranger Things')
  end

  it 'deberia devolver el titulo de la serie de un capitulo' do
    serie = Serie.new('S1', 'Friends', 'Comedia', 2000)
    capitulo = Capitulo.new('EP3', 3)
    serie.agregar_capitulo(capitulo, 1)
    allow(repositorio_peliculas).to receive(:buscar_por_codigo).with('EP3').and_return(nil)
    allow(repositorio_capitulos).to receive(:buscar_por_codigo).with('EP3').and_return(capitulo)
    allow(repositorio_miniseries).to receive(:all).and_return([])
    allow(repositorio_series).to receive(:all).and_return([serie])

    expect(catalogo.titulo_contenido('EP3')).to eq('Friends')
  end

  it 'deberia devolver nil si el contenido no existe' do
    allow(repositorio_peliculas).to receive(:buscar_por_codigo).with('X').and_return(nil)
    allow(repositorio_capitulos).to receive(:buscar_por_codigo).with('X').and_return(nil)

    expect(catalogo.titulo_contenido('X')).to be_nil
  end
end
