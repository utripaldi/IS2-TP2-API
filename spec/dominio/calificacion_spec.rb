require 'spec_helper'
require_relative '../../dominio/calificacion'
require_relative '../../dominio/errores'

describe Calificacion do
  let(:usuario) { Struct.new(:email).new('carlos@test.com') }
  let(:contenido) { Struct.new(:codigo).new('P1') }

  it 'se crea con un usuario, un contenido y un puntaje entre 1 y 5' do
    calificacion = described_class.new(usuario, contenido, 5)

    expect(calificacion.usuario).to eq(usuario)
    expect(calificacion.contenido).to eq(contenido)
    expect(calificacion.puntaje).to eq(5)
  end

  it 'acepta el puntaje como texto' do
    calificacion = described_class.new(usuario, contenido, '3')

    expect(calificacion.puntaje).to eq(3)
  end

  it 'rechaza un puntaje menor a 1' do
    expect do
      described_class.new(usuario, contenido, 0)
    end.to raise_error(DatoInvalidoError)
  end

  it 'rechaza un puntaje mayor a 5' do
    expect do
      described_class.new(usuario, contenido, 6)
    end.to raise_error(DatoInvalidoError)
  end

  it 'rechaza un puntaje que no es numerico' do
    expect do
      described_class.new(usuario, contenido, 'excelente')
    end.to raise_error(DatoInvalidoError)
  end

  it 'rechaza un puntaje decimal' do
    expect do
      described_class.new(usuario, contenido, 3.5)
    end.to raise_error(DatoInvalidoError)
  end

  it 'rechaza una calificacion sin usuario' do
    expect do
      described_class.new(nil, contenido, 5)
    end.to raise_error(DatoInvalidoError)
  end

  it 'rechaza una calificacion sin contenido' do
    expect do
      described_class.new(usuario, nil, 5)
    end.to raise_error(DatoInvalidoError)
  end
end
