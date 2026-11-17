require 'spec_helper'
require_relative '../../dominio/reporte_calificaciones'
require_relative '../../dominio/catalogo'
require_relative '../../dominio/interacciones'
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

  describe '#to_h' do
    it 'devuelve listas vacias cuando no hay contenidos en el catalogo' do
      allow(catalogo).to receive(:todos_los_contenidos).and_return([])
      allow(interacciones).to receive(:metricas_por_contenidos).with([]).and_return({})

      expect(reporte.to_h).to eq(peliculas: [], series: [], miniseries: [])
    end

    it 'devuelve contenidos con metricas por defecto en cero si no fueron calificados' do
      allow(catalogo).to receive(:todos_los_contenidos).and_return([pelicula])
      allow(interacciones).to receive(:metricas_por_contenidos).with([pelicula]).and_return({})

      expect(reporte.to_h).to eq(
        peliculas: [{
          codigo: 'P1', titulo: 'Inception', genero: 'Ficción', anio: 2010,
          likes: 0, dislikes: 0
        }],
        series: [],
        miniseries: []
      )
    end

    it 'devuelve el reporte consolidado agrupado por tipo de contenido' do
      todos = [pelicula, serie, miniserie]
      metricas = {
        'P1' => { likes: 2, dislikes: 1 },
        'S1' => { likes: 4, dislikes: 0 },
        'MS1' => { likes: 0, dislikes: 2 }
      }
      allow(catalogo).to receive(:todos_los_contenidos).and_return(todos)
      allow(interacciones).to receive(:metricas_por_contenidos).with(todos).and_return(metricas)

      esperado = {
        peliculas: [{
          codigo: 'P1', titulo: 'Inception', genero: 'Ficción', anio: 2010,
          likes: 2, dislikes: 1
        }],
        series: [{
          codigo: 'S1', titulo: 'Breaking Bad', genero: 'Drama', anio: 2008,
          likes: 4, dislikes: 0
        }],
        miniseries: [{
          codigo: 'MS1', titulo: 'Chernobyl', genero: 'Drama', anio: 2019,
          likes: 0, dislikes: 2
        }]
      }
      expect(reporte.to_h).to eq(esperado)
    end
  end
end
