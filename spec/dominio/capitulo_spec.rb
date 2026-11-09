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
end
