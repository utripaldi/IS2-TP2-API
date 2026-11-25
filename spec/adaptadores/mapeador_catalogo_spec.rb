require 'spec_helper'
require_relative '../../adaptadores/mapeador_catalogo'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/serie'

describe MapeadorCatalogo do
  let(:fecha) { Time.now }

  it 'serializa películas con la clave anio' do
    pelicula = Pelicula.new('P1', 'Inception', 'Ficción', 2010)

    resultado = described_class.peliculas([pelicula])

    expect(resultado).to eq([{ codigo: 'P1', titulo: 'Inception', genero: 'Ficción',
                               anio: 2010 }])
  end

  it 'serializa miniseries con sus capítulos' do
    miniserie = Miniserie.new('MS1', 'Chernobyl', 'Drama', 2019)
    miniserie.agregar_capitulo(Capitulo.new('EP1', 1), fecha)

    resultado = described_class.miniseries([miniserie])

    expect(resultado.first[:anio]).to eq(2019)
    expect(resultado.first[:capitulos]).to eq([{ numero: 1, codigo: 'EP1' }])
  end

  it 'serializa series con sus temporadas y capítulos' do
    serie = Serie.new('S1', 'Friends', 'Comedia', 2000)
    serie.agregar_capitulo(Capitulo.new('EP1', 1), 1, fecha)

    resultado = described_class.series([serie])

    expect(resultado.first[:anio]).to eq(2000)
    expect(resultado.first[:temporadas].first[:numero]).to eq(1)
    expect(resultado.first[:temporadas].first[:capitulos])
      .to eq([{ numero: 1, codigo: 'EP1' }])
  end
end
