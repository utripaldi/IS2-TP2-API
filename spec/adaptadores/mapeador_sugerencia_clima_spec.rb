require 'spec_helper'
require_relative '../../adaptadores/mapeador_sugerencia_clima'
require_relative '../../dominio/sugerencia_clima'
require_relative '../../dominio/pelicula'

describe MapeadorSugerenciaClima do
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ciencia Ficción', 2010) }
  let(:sugerencia) { SugerenciaClima.new(pelicula, :lluvia_hoy) }

  it 'mapea una SugerenciaClima a estructura json' do
    json = described_class.to_json(sugerencia)

    expect(json).to eq(
      codigo: 'P1',
      titulo: 'Inception',
      tipo: :pelicula,
      clima: :lluvia_hoy
    )
  end
end
