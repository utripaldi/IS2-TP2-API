require 'spec_helper'
require_relative '../../dominio/sugerencia_likes'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/errores'

describe SugerenciaLikes do
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ciencia Ficción', 2010) }

  it 'expone codigo, titulo, tipo y cantidad de likes' do
    sugerencia = described_class.new(pelicula, 5)

    expect(sugerencia.codigo).to eq('P1')
    expect(sugerencia.titulo).to eq('Inception')
    expect(sugerencia.tipo).to eq(:pelicula)
    expect(sugerencia.likes).to eq(5)
  end

  it 'rechaza contenido nulo' do
    expect { described_class.new(nil, 5) }.to raise_error(DatoInvalidoError)
  end
end
