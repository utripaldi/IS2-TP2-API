require 'integration_helper'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/miniserie'
require_relative '../../persistencia/repositorio_capitulos'

describe RepositorioCapitulos do
  let(:repositorio) { RepositorioCapitulos.new }

  it 'deberia guardar y asignar id si el capitulo es nuevo' do
    capitulo = Capitulo.new('CAP1', 1)
    repositorio.guardar_en_temporada(capitulo, 1)
    expect(capitulo.id).not_to be_nil
  end

  it 'deberia recuperar todos los capitulos' do
    cantidad_de_capitulos_iniciales = repositorio.all.size
    capitulo = Capitulo.new('CAP2', 2)
    repositorio.guardar_en_temporada(capitulo, 1)
    expect(repositorio.all.size).to be(cantidad_de_capitulos_iniciales + 1)
  end

  it 'deberia recuperar una capitulo por codigo' do
    capitulo = Capitulo.new('CAP1', 1)
    repositorio.guardar_en_temporada(capitulo, 1)
    capitulo_recuperada = repositorio.buscar_por_codigo('CAP1')
    expect(capitulo_recuperada).not_to be_nil
    expect(capitulo_recuperada.numero).to eq(1)
  end

  it 'deberia guardar y buscar por id de temporada' do
    capitulo1 = Capitulo.new('CAP1', 1)
    capitulo2 = Capitulo.new('CAP2', 2)
    repositorio.guardar_en_temporada(capitulo1, 1)
    repositorio.guardar_en_temporada(capitulo2, 1)

    capitulos_primera_temporada = repositorio.buscar_por_temporada(1)
    expect(capitulos_primera_temporada.size).to eq(2)
    expect(capitulos_primera_temporada.first.numero).to eq(1)
  end

  it 'deberia recuperar la fecha y hora de incorporacion de un capitulo' do
    antes_de_guardar = Time.now
    capitulo = Capitulo.new('CAP3', 3)

    repositorio.guardar_en_temporada(capitulo, 1)
    capitulo_recuperado = repositorio.buscar_por_codigo('CAP3')

    expect(capitulo_recuperado.created_on).to be_a(Time)
    expect(capitulo_recuperado.created_on)
      .to be_between(antes_de_guardar - 1, Time.now + 1)
  end
end
