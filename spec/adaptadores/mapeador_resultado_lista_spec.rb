require 'spec_helper'
require_relative '../../adaptadores/mapeador_resultado_lista'
require_relative '../../dominio/resultado_agregar_lista'
require_relative '../../dominio/resultado_quitar_lista'
require_relative '../../dominio/pelicula'

describe MapeadorResultadoLista do
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ciencia Ficción', 2010) }
  let(:datos_contenido) { { codigo: 'P1', titulo: 'Inception', tipo: :pelicula } }

  it 'mapea el resultado de agregar a una estructura json' do
    resultado = ResultadoAgregarLista.new(pelicula, 8, true)
    esperado = datos_contenido.merge(cantidad: 8, agregado: true)
    expect(described_class.to_json(resultado)).to eq(esperado)
  end

  it 'mapea el resultado de quitar a una estructura json' do
    resultado = ResultadoQuitarLista.new(pelicula, 7)
    expect(described_class.to_json(resultado)).to eq(datos_contenido.merge(cantidad: 7))
  end
end
