require 'spec_helper'
require_relative '../../dominio/contenidos'
require_relative '../../dominio/reporte_calificaciones'
require_relative '../../dominio/catalogo'
require_relative '../../dominio/interacciones'
require_relative '../../dominio/metricas_contenidos'
require_relative '../../dominio/metrica_contenido'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/serie'
require_relative '../../dominio/miniserie'

describe ReporteCalificaciones do
  let(:catalogo) { instance_double(Catalogo) }
  let(:interacciones) { instance_double(Interacciones) }
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ficción', 2010) }
  let(:serie) { Serie.new('S1', 'Breaking Bad', 'Drama', 2008) }
  let(:miniserie) { Miniserie.new('MS1', 'Chernobyl', 'Drama', 2019) }

  subject(:reporte) { described_class.new(catalogo, interacciones) }

  def construir_contenidos(elementos = [])
    contenidos = Contenidos.new
    elementos.each { |elemento| contenidos.agregar(elemento) }
    contenidos
  end

  describe 'contenidos calificados' do
    it 'devuelve listas vacias cuando no hay contenidos en el catalogo' do
      contenidos = construir_contenidos
      allow(catalogo).to receive(:contenidos).and_return(contenidos)
      allow(interacciones).to receive(:metricas_por_contenidos)
        .with(contenidos)
        .and_return(MetricasContenidos.new)

      expect(reporte.peliculas.vacio?).to be(true)
      expect(reporte.series.vacio?).to be(true)
      expect(reporte.miniseries.vacio?).to be(true)
    end

    it 'devuelve contenidos con metricas por defecto en cero si no fueron calificados' do
      contenidos = construir_contenidos([pelicula])
      allow(catalogo).to receive(:contenidos).and_return(contenidos)
      allow(interacciones).to receive(:metricas_por_contenidos)
        .with(contenidos)
        .and_return(MetricasContenidos.new)

      expect(reporte.peliculas.siguiente).to have_attributes(
        codigo: 'P1', titulo: 'Inception', genero: 'Ficción', anio: 2010,
        likes: 0, dislikes: 0
      )
      expect(reporte.series.vacio?).to be(true)
      expect(reporte.miniseries.vacio?).to be(true)
    end

    it 'devuelve el reporte consolidado agrupado por tipo de contenido' do
      todos = [pelicula, serie, miniserie]
      metricas = MetricasContenidos.new
      metricas.agregar('P1', MetricaContenido.new(likes: 2, dislikes: 1))
      metricas.agregar('S1', MetricaContenido.new(likes: 4, dislikes: 0))
      metricas.agregar('MS1', MetricaContenido.new(likes: 0, dislikes: 2))
      contenidos = construir_contenidos(todos)
      allow(catalogo).to receive(:contenidos).and_return(contenidos)
      allow(interacciones).to receive(:metricas_por_contenidos)
        .with(contenidos)
        .and_return(metricas)

      expect(reporte.peliculas.siguiente).to have_attributes(
        codigo: 'P1', titulo: 'Inception', genero: 'Ficción', anio: 2010,
        likes: 2, dislikes: 1
      )
      expect(reporte.series.siguiente).to have_attributes(
        codigo: 'S1', titulo: 'Breaking Bad', genero: 'Drama', anio: 2008,
        likes: 4, dislikes: 0
      )
      expect(reporte.miniseries.siguiente).to have_attributes(
        codigo: 'MS1', titulo: 'Chernobyl', genero: 'Drama', anio: 2019,
        likes: 0, dislikes: 2
      )
    end
  end
end
