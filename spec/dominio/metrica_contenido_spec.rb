require 'spec_helper'
require_relative '../../dominio/metrica_contenido'

describe MetricaContenido do
  it 'expone el codigo y los conteos de likes y dislikes' do
    metrica = described_class.new('P1', likes: 3, dislikes: 1)

    expect(metrica.codigo).to eq('P1')
    expect(metrica.likes).to eq(3)
    expect(metrica.dislikes).to eq(1)
  end

  it 'inicializa los conteos en cero por defecto' do
    metrica = described_class.new('P1')

    expect(metrica.likes).to eq(0)
    expect(metrica.dislikes).to eq(0)
  end

  it 'permite construir la metrica sin codigo' do
    metrica = described_class.new(likes: 2, dislikes: 1)

    expect(metrica.codigo).to be_nil
    expect(metrica.likes).to eq(2)
    expect(metrica.dislikes).to eq(1)
  end
end
