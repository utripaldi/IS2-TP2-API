require_relative '../../dominio/detalles_omdb'

describe DetallesOmdb do
  it 'almacena director, actores y sinopsis' do
    detalles = described_class.new(
      director: 'Bong Joon Ho',
      actores: 'Song Kang-ho, Lee Sun-kyun',
      sinopsis: 'Una familia pobre se infiltra en una adinerada.'
    )

    expect(detalles.director).to eq('Bong Joon Ho')
    expect(detalles.actores).to eq('Song Kang-ho, Lee Sun-kyun')
    expect(detalles.sinopsis).to eq('Una familia pobre se infiltra en una adinerada.')
  end
end
