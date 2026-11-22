require_relative '../../dominio/sugerencia_detallada'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/detalles_omdb'
require_relative '../../dominio/errores'

describe SugerenciaDetallada do
  let(:pelicula) { Pelicula.new('P1', 'Parasite', 'Drama', 2019) }
  let(:detalles) do
    DetallesOmdb.new(
      director: 'Bong Joon Ho',
      actores: 'Song Kang-ho, Lee Sun-kyun',
      sinopsis: 'Una familia pobre se infiltra en una familia adinerada.'
    )
  end

  it 'delega atributos basicos en el contenido' do
    sugerencia = described_class.new(pelicula, detalles)

    expect(sugerencia.codigo).to eq('P1')
    expect(sugerencia.titulo).to eq('Parasite')
    expect(sugerencia.genero).to eq('Drama')
    expect(sugerencia.anio).to eq(2019)
    expect(sugerencia.tipo).to eq(:pelicula)
  end

  it 'expone director, actores y sinopsis enriquecidos' do
    sugerencia = described_class.new(pelicula, detalles)

    expect(sugerencia.director).to eq('Bong Joon Ho')
    expect(sugerencia.actores).to eq('Song Kang-ho, Lee Sun-kyun')
    expect(sugerencia.sinopsis).to eq('Una familia pobre se infiltra en una familia adinerada.')
  end

  it 'rechaza contenido nulo' do
    expect { described_class.new(nil, detalles) }.to raise_error(DatoInvalidoError)
  end
end
