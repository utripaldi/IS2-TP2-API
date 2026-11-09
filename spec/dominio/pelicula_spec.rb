require 'spec_helper'
require_relative '../../dominio/pelicula'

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
end
