require 'spec_helper'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/errores'

describe Temporada do
  let(:numero) { 1 }

  it 'deberia tener un numero' do
    temporada = Temporada.new(numero)
    expect(temporada.numero).to eq(numero)
  end

  it 'deberia lanzar DatoInvalidoError si el numero es nulo o no es un entero positivo' do
    expect { Temporada.new(nil) }.to raise_error(DatoInvalidoError)
    expect { Temporada.new('') }.to raise_error(DatoInvalidoError)
    expect { Temporada.new(-1) }.to raise_error(DatoInvalidoError)
    expect { Temporada.new(0) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia poder agregar un capitulo' do
    temporada = Temporada.new(numero)
    capitulo = Capitulo.new('C1', 1)
    temporada.agregar_capitulo(capitulo)
    expect(temporada.capitulos.values).to include(capitulo)
  end

  it 'deberia lanzar DatoInvalidoError si se intenta agregar un capitulo nulo' do
    temporada = Temporada.new(numero)
    expect { temporada.agregar_capitulo(nil) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidaError si se intenta agregar un capitulo con codigo existente' do
    temporada = Temporada.new(numero)
    capitulo = Capitulo.new('C1', 1)
    temporada.agregar_capitulo(capitulo)
    capitulo_repetido = Capitulo.new('C1', 1)
    expect { temporada.agregar_capitulo(capitulo_repetido) }.to raise_error(DatoInvalidoError)
  end
end
