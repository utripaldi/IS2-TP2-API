require 'spec_helper'
require_relative '../../dominio/serie'
require_relative '../../dominio/errores'

describe Serie do
  let(:codigo) { 'S1' }
  let(:titulo) { 'Breaking Bad' }
  let(:genero) { 'Drama' }
  let(:anio) { 2008 }

  it 'deberia tener codigo, titulo, genero y anio' do
    serie = Serie.new(codigo, titulo, genero, anio)
    expect(serie.codigo).to eq(codigo)
    expect(serie.titulo).to eq(titulo)
    expect(serie.genero).to eq(genero)
    expect(serie.anio).to eq(anio)
  end

  it 'deberia lanzar DatoInvalidoError si el codigo es nulo o vacio' do
    expect { Serie.new(nil, titulo, genero, anio) }.to raise_error(DatoInvalidoError)
    expect { Serie.new('', titulo, genero, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el titulo es nulo o vacio' do
    expect { Serie.new(codigo, nil, genero, anio) }.to raise_error(DatoInvalidoError)
    expect { Serie.new(codigo, '', genero, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el genero es nulo o	vacio' do
    expect { Serie.new(codigo, titulo, nil, anio) }.to raise_error(DatoInvalidoError)
    expect { Serie.new(codigo, titulo, '', anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el anio es nulo o no es un entero' do
    expect { Serie.new(codigo, titulo, genero, nil) }.to raise_error(DatoInvalidoError)
    expect { Serie.new(codigo, titulo, genero, '') }.to raise_error(DatoInvalidoError)
  end

  it 'deberia poder agregar un capitulo a una temporada' do
    serie = Serie.new(codigo, titulo, genero, anio)
    capitulo = Capitulo.new('C1', 1)
    num_temporada = 1
    serie.agregar_capitulo(capitulo, num_temporada)
    expect(serie.temporadas[num_temporada].capitulos.values).to include(capitulo)
  end

  it 'deberia lanzar DatoInvalidoError si se intenta agregar un capitulo nulo' do
    serie = Serie.new(codigo, titulo, genero, anio)
    num_temporada = 1
    expect { serie.agregar_capitulo(nil, num_temporada) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si se intenta agregar un
   capitulo con codigo existente en la misma temporada' do
    serie = Serie.new(codigo, titulo, genero, anio)
    capitulo = Capitulo.new('C1', 1)
    num_temporada = 1
    serie.agregar_capitulo(capitulo, num_temporada)
    capitulo_repetido = Capitulo.new('C1', 1)
    expect do
      serie.agregar_capitulo(capitulo_repetido, num_temporada)
    end.to raise_error(DatoInvalidoError)
  end
end
