require 'integration_helper'
require_relative '../../dominio/capitulo'
require_relative '../../persistencia/repositorio_capitulos'

describe RepositorioCapitulos do
  let(:repositorio) { RepositorioCapitulos.new }

  it 'deberia guardar y asignar id si el capitulo es nuevo' do
    capitulo = Capitulo.new('CAP1', 1)
    repositorio.save(capitulo)
    expect(capitulo.id).not_to be_nil
  end

  it 'deberia recuperar todos los capitulos' do
    cantidad_de_capitulos_iniciales = repositorio.all.size
    capitulo = Capitulo.new('CAP2', 2)
    repositorio.save(capitulo)
    expect(repositorio.all.size).to be(cantidad_de_capitulos_iniciales + 1)
  end

  it 'deberia recuperar una capitulo por codigo' do
    capitulo = Capitulo.new('CAP1', 1)
    repositorio.save(capitulo)
    capitulo_recuperada = repositorio.buscar_por_codigo('CAP1')
    expect(capitulo_recuperada).not_to be_nil
    expect(capitulo_recuperada.numero).to eq(1)
  end
end
