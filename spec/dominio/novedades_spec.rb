require_relative '../../dominio/novedades'

describe Novedades do
  let(:contenido1) { double('Contenido1', codigo: 'C1') }
  let(:contenido2) { double('Contenido2', codigo: 'C2') }

  it 'se inicializa vacio por defecto' do
    novedades = described_class.new
    expect(novedades.to_a).to be_empty
  end

  it 'itera sobre los contenidos como Enumerable' do
    novedades = described_class.new([contenido1, contenido2])
    expect(novedades.map(&:codigo)).to eq(%w[C1 C2])
    expect(novedades.count).to eq(2)
  end
end
