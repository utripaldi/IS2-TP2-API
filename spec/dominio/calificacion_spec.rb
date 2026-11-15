require 'spec_helper'
require_relative '../../dominio/calificacion'
require_relative '../../dominio/visualizacion'
require_relative '../../dominio/errores'

describe Calificacion do
  let(:usuario) { Struct.new(:email).new('carlos@test.com') }
  let(:contenido) { Struct.new(:codigo).new('P1') }
  let(:visualizacion) { Visualizacion.new(usuario, contenido) }

  it 'se crea con una visualizacion y un puntaje entre 1 y 5' do
    calificacion = described_class.new(visualizacion, 5)

    expect(calificacion.visualizacion).to eq(visualizacion)
    expect(calificacion.puntaje).to eq(5)
  end

  it 'acepta el puntaje como texto' do
    calificacion = described_class.new(visualizacion, '3')

    expect(calificacion.puntaje).to eq(3)
  end

  it 'rechaza un puntaje menor a 1' do
    expect do
      described_class.new(visualizacion, 0)
    end.to raise_error(DatoInvalidoError)
  end

  it 'rechaza un puntaje mayor a 5' do
    expect do
      described_class.new(visualizacion, 6)
    end.to raise_error(DatoInvalidoError)
  end

  it 'rechaza un puntaje que no es numerico' do
    expect do
      described_class.new(visualizacion, 'excelente')
    end.to raise_error(DatoInvalidoError)
  end

  it 'rechaza un puntaje decimal' do
    expect do
      described_class.new(visualizacion, 3.5)
    end.to raise_error(DatoInvalidoError)
  end

  it 'rechaza una calificacion sin visualizacion' do
    expect do
      described_class.new(nil, 5)
    end.to raise_error(DatoInvalidoError)
  end

  it 'es like cuando el puntaje es 4 o 5' do
    expect(described_class.new(visualizacion, 4).like?).to be true
    expect(described_class.new(visualizacion, 5).like?).to be true
    expect(described_class.new(visualizacion, 3).like?).to be false
  end

  it 'es dislike cuando el puntaje es 1 o 2' do
    expect(described_class.new(visualizacion, 1).dislike?).to be true
    expect(described_class.new(visualizacion, 2).dislike?).to be true
    expect(described_class.new(visualizacion, 3).dislike?).to be false
  end
end
