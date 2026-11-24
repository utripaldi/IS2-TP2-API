require 'spec_helper'
require_relative '../../dominio/sugerencia_clima'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/errores'

describe SugerenciaClima do
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ciencia Ficción', 2010) }

  it 'expone codigo, titulo, tipo y clima asociado' do
    sugerencia = described_class.new(pelicula, :despejado)

    expect(sugerencia.codigo).to eq('P1')
    expect(sugerencia.titulo).to eq('Inception')
    expect(sugerencia.tipo).to eq(:pelicula)
    expect(sugerencia.clima).to eq(:despejado)
  end

  it 'rechaza contenido nulo' do
    expect { described_class.new(nil, :despejado) }.to raise_error(DatoInvalidoError)
  end
end
