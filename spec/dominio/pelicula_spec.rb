require 'spec_helper'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/errores'

describe Pelicula do
  let(:codigo) { 'P1' }
  let(:titulo) { 'Inception' }
  let(:genero) { 'Sci-Fi' }
  let(:anio) { 2010 }

  it 'deberia tener un codigo, titulo, genero y anio' do
    pelicula = Pelicula.new(codigo, titulo, genero, anio)
    expect(pelicula.codigo).to eq(codigo)
    expect(pelicula.titulo).to eq(titulo)
    expect(pelicula.genero).to eq(genero)
    expect(pelicula.anio).to eq(anio)
  end

  it 'deberia lanzar un error si el codigo es nulo' do
    expect { Pelicula.new(nil, titulo, genero, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar un error si el titulo es nulo' do
    expect { Pelicula.new(codigo, nil, genero, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar un error si el genero es nulo' do
    expect { Pelicula.new(codigo, titulo, nil, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar un error si el anio es nulo' do
    expect { Pelicula.new(codigo, titulo, genero, nil) }.to raise_error(DatoInvalidoError)
  end
end
