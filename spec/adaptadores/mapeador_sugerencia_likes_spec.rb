require 'spec_helper'
require_relative '../../adaptadores/mapeador_sugerencia_likes'
require_relative '../../dominio/sugerencia_likes'
require_relative '../../dominio/pelicula'

describe MapeadorSugerenciaLikes do
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ciencia Ficción', 2010) }
  let(:sugerencia) { SugerenciaLikes.new(pelicula, 4) }

  it 'mapea una SugerenciaLikes a estructura json' do
    json = described_class.to_json(sugerencia)

    expect(json).to eq(
      codigo: 'P1',
      titulo: 'Inception',
      likes: 4
    )
  end
end
