require 'spec_helper'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/errores'

describe Capitulo do
  let(:codigo) { 'CAP1' }
  let(:codigo_miniserie) { 'MS1' }
  let(:numero) { 1 }

  it 'deberia tener un codigo, codigo de miniserie y numero' do
    capitulo = Capitulo.new(codigo, codigo_miniserie, numero)
    expect(capitulo.codigo).to eq(codigo)
    expect(capitulo.codigo_miniserie).to eq(codigo_miniserie)
    expect(capitulo.numero).to eq(numero)
  end

  it 'deberia lanzar DatoInvalidoError si el codigo es nulo o vacio' do
    expect { Capitulo.new(nil, codigo_miniserie, numero) }.to raise_error(DatoInvalidoError)
    expect { Capitulo.new('', codigo_miniserie, numero) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el codigo de miniserie es nulo o vacio' do
    expect { Capitulo.new(codigo, nil, numero) }.to raise_error(DatoInvalidoError)
    expect { Capitulo.new(codigo, '', numero) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el numero es nulo o no es un entero' do
    expect { Capitulo.new(codigo, codigo_miniserie, nil) }.to raise_error(DatoInvalidoError)
    expect { Capitulo.new(codigo, codigo_miniserie, '') }.to raise_error(DatoInvalidoError)
    expect { Capitulo.new(codigo, codigo_miniserie, 'abc') }.to raise_error(DatoInvalidoError)
  end
end
