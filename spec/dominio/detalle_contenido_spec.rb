require 'spec_helper'
require_relative '../../dominio/detalle_pelicula'
require_relative '../../dominio/detalle_miniserie'
require_relative '../../dominio/detalle_serie'

describe DetallePelicula do
  let(:detalle) { described_class.new(titulo: 'Inception') }

  it 'describe la pelicula por su titulo' do
    expect(detalle.descripcion).to eq('Inception')
  end

  it 'serializa solo la descripcion' do
    expect(detalle.to_h).to eq(descripcion: 'Inception')
  end
end

describe DetalleMiniserie do
  let(:detalle) { described_class.new(titulo: 'Stranger Things', capitulo: 2) }

  it 'describe el capitulo de la miniserie' do
    expect(detalle.descripcion).to eq('el capítulo 2 de Stranger Things')
  end

  it 'serializa solo la descripcion' do
    expect(detalle.to_h).to eq(descripcion: 'el capítulo 2 de Stranger Things')
  end
end

describe DetalleSerie do
  let(:detalle) { described_class.new(titulo: 'Friends', capitulo: 3, temporada: 1) }

  it 'describe el capitulo y la temporada de la serie' do
    expect(detalle.descripcion).to eq('el capítulo 3 de la temporada 1 de Friends')
  end

  it 'serializa solo la descripcion' do
    expect(detalle.to_h).to eq(descripcion: 'el capítulo 3 de la temporada 1 de Friends')
  end
end
