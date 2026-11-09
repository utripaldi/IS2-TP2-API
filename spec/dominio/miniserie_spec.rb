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
end
