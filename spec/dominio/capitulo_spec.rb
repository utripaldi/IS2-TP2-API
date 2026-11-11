require 'spec_helper'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/errores'

describe Capitulo do
  let(:codigo) { 'CAP1' }
  let(:numero) { 1 }

  it 'deberia tener un codigo y numero' do
    capitulo = Capitulo.new(codigo, numero)
    expect(capitulo.codigo).to eq(codigo)
    expect(capitulo.numero).to eq(numero)
  end

  it 'deberia lanzar DatoInvalidoError si el codigo es nulo o vacio' do
    expect { Capitulo.new(nil, numero) }.to raise_error(DatoInvalidoError)
    expect { Capitulo.new('', numero) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el numero es nulo o no es un entero' do
    expect { Capitulo.new(codigo, nil) }.to raise_error(DatoInvalidoError)
    expect { Capitulo.new(codigo, '') }.to raise_error(DatoInvalidoError)
    expect { Capitulo.new(codigo, 'abc') }.to raise_error(DatoInvalidoError)
  end
end
