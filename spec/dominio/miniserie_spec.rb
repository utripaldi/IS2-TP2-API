require 'spec_helper'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/errores'

describe Miniserie do
  let(:codigo) { 'MS1' }
  let(:titulo) { 'Chernobyl' }
  let(:genero) { 'Drama' }
  let(:anio) { 2016 }

  it 'deberia tener codigo, titulo, genero y anio' do
    miniserie = Miniserie.new(codigo, titulo, genero, anio)
    expect(miniserie.codigo).to eq(codigo)
    expect(miniserie.titulo).to eq(titulo)
    expect(miniserie.genero).to eq(genero)
    expect(miniserie.anio).to eq(anio)
  end

  it 'deberia lanzar DatoInvalidoError si el codigo es nulo o vacio' do
    expect { Miniserie.new(nil, titulo, genero, anio) }.to raise_error(DatoInvalidoError)
    expect { Miniserie.new('', titulo, genero, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el titulo es nulo o vacio' do
    expect { Miniserie.new(codigo, nil, genero, anio) }.to raise_error(DatoInvalidoError)
    expect { Miniserie.new(codigo, '', genero, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el genero es nulo o vacio' do
    expect { Miniserie.new(codigo, titulo, nil, anio) }.to raise_error(DatoInvalidoError)
    expect { Miniserie.new(codigo, titulo, '', anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el anio es nulo o no es un entero' do
    expect { Miniserie.new(codigo, titulo, genero, nil) }.to raise_error(DatoInvalidoError)
    expect { Miniserie.new(codigo, titulo, genero, '') }.to raise_error(DatoInvalidoError)
  end
end
