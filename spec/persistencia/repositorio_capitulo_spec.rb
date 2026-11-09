require 'integration_helper'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/miniserie'
require_relative '../../persistencia/repositorio_capitulos'
require_relative '../../persistencia/repositorio_miniseries'

describe RepositorioCapitulos do
  let(:repositorio) { RepositorioCapitulos.new }
  let(:repositorio_miniseries) { RepositorioMiniseries.new }

  before do
    repositorio_miniseries.save(Miniserie.new('MS1', 'Chernobyl', 'Drama', 2019))
    repositorio_miniseries.save(Miniserie.new('MS2', 'Dark', 'Ficción', 2019))
  end

  it 'deberia guardar y asignar id si el capitulo es nuevo' do
    capitulo = Capitulo.new('CAP1', 'MS1', 1)
    repositorio.save(capitulo)
    expect(capitulo.id).not_to be_nil
  end

  it 'deberia recuperar todos los capitulos' do
    cantidad_de_capitulos_iniciales = repositorio.all.size
    capitulo = Capitulo.new('CAP2', 'MS2', 2)
    repositorio.save(capitulo)
    expect(repositorio.all.size).to be(cantidad_de_capitulos_iniciales + 1)
  end

  it 'deberia recuperar una capitulo por codigo' do
    capitulo = Capitulo.new('CAP1', 'MS1', 1)
    repositorio.save(capitulo)
    capitulo_recuperada = repositorio.buscar_por_codigo('CAP1')
    expect(capitulo_recuperada).not_to be_nil
    expect(capitulo_recuperada.numero).to eq(1)
    expect(capitulo_recuperada.codigo_miniserie).to eq('MS1')
  end

  it 'deberia recuperar capitulos por codigo de miniserie' do
    capitulo1 = Capitulo.new('CAP1', 'MS1', 1)
    capitulo2 = Capitulo.new('CAP2', 'MS1', 2)
    repositorio.save(capitulo1)
    repositorio.save(capitulo2)
    capitulos_recuperados = repositorio.buscar_por_codigo_miniserie('MS1')
    expect(capitulos_recuperados.size).to eq(2)
    expect(capitulos_recuperados.map(&:codigo)).to contain_exactly('CAP1', 'CAP2')
  end

  it 'deberia recuperar capitulos por id de miniserie' do
    miniserie = repositorio_miniseries.buscar_por_codigo('MS1')
    capitulo1 = Capitulo.new('CAP1', 'MS1', 1)
    capitulo2 = Capitulo.new('CAP2', 'MS1', 2)
    repositorio.save(capitulo1)
    repositorio.save(capitulo2)
    capitulos_recuperados = repositorio.buscar_por_miniserie_id(miniserie.id)
    expect(capitulos_recuperados.size).to eq(2)
    expect(capitulos_recuperados.map(&:codigo)).to contain_exactly('CAP1', 'CAP2')
  end
end
