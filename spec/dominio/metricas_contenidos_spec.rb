require 'spec_helper'
require_relative '../../dominio/metricas_contenidos'

describe MetricasContenidos do
  let(:metrica) { MetricaContenido.new('P1', likes: 2, dislikes: 1) }

  it 'permite agregar y recuperar metricas por codigo' do
    metricas = described_class.new.agregar(metrica)

    expect(metricas['P1']).to eq(metrica)
    expect(metricas.para('P1')).to eq(metrica)
    expect(metricas.size).to eq(1)
  end

  it 'permite agregar una metrica indicando el codigo por separado' do
    metrica_sin_codigo = MetricaContenido.new(likes: 2, dislikes: 1)
    metricas = described_class.new.agregar('P1', metrica_sin_codigo)

    expect(metricas['P1']).to eq(metrica_sin_codigo)
    expect(metricas['P1'].codigo).to eq('P1')
  end

  it 'devuelve una metrica en cero para un codigo inexistente' do
    expect(described_class.new.para('P2')).to have_attributes(likes: 0, dislikes: 0)
  end

  it 'es enumerable sobre las metricas de dominio' do
    metricas = described_class.new([metrica])

    expect(metricas.to_a).to eq([metrica])
    expect(metricas).not_to be_empty
  end
end
