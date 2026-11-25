require 'spec_helper'
require_relative '../../dominio/calificacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/visualizacion'
require_relative '../../dominio/errores'

describe Calificacion do
  let(:usuario) { Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos') }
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

  describe '#like?' do
    it 'es true con puntaje 4 o 5' do
      expect(described_class.new(visualizacion, 4)).to be_like
      expect(described_class.new(visualizacion, 5)).to be_like
    end

    it 'es false con puntaje menor a 4' do
      expect(described_class.new(visualizacion, 3)).not_to be_like
    end
  end

  describe '#dislike?' do
    it 'es true con puntaje 1 o 2' do
      expect(described_class.new(visualizacion, 1)).to be_dislike
      expect(described_class.new(visualizacion, 2)).to be_dislike
    end

    it 'es false con puntaje mayor a 2' do
      expect(described_class.new(visualizacion, 3)).not_to be_dislike
    end
  end

  describe '.like?' do
    it 'aplica el umbral al promedio' do
      expect(described_class.like?(4.0)).to be true
      expect(described_class.like?(3.9)).to be false
    end
  end

  describe '.dislike?' do
    it 'aplica el umbral al promedio' do
      expect(described_class.dislike?(2.0)).to be true
      expect(described_class.dislike?(2.1)).to be false
    end
  end

  describe '#de_usuario?' do
    it 'es true si la visualizacion pertenece al usuario' do
      calificacion = described_class.new(visualizacion, 5)

      expect(calificacion.de_usuario?(usuario)).to be true
    end

    it 'es false si la visualizacion pertenece a otro usuario' do
      calificacion = described_class.new(visualizacion, 5)
      otro_usuario = Usuario.new('otro@test.com', 'Otro', '654321', '@otro')

      expect(calificacion.de_usuario?(otro_usuario)).to be false
    end
  end
end
