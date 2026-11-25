require 'spec_helper'
require_relative '../../adaptadores/mapeador_likes'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/serie'
require_relative '../../dominio/miniserie'

describe MapeadorLikes do
  it 'agrupa los contenidos likeados por tipo' do
    pelicula = Pelicula.new('P1', 'Inception', 'Ciencia Ficción', 2010)
    serie = Serie.new('S1', 'Breaking Bad', 'Crimen, Drama', 2008)
    miniserie = Miniserie.new('M1', 'Chernobyl', 'Drama, Historia', 2019)

    resultado = described_class.to_json([pelicula, serie, miniserie])

    expect(resultado).to eq(
      peliculas: [{ titulo: 'Inception', genero: 'Ciencia Ficción', anio: 2010 }],
      series: [{ titulo: 'Breaking Bad', genero: 'Crimen, Drama', anio: 2008 }],
      miniseries: [{ titulo: 'Chernobyl', genero: 'Drama, Historia', anio: 2019 }]
    )
  end

  it 'devuelve los grupos vacios cuando no hay likes' do
    expect(described_class.to_json([])).to eq(
      peliculas: [], series: [], miniseries: []
    )
  end
end
