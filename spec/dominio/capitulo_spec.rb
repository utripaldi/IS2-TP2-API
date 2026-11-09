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
end
