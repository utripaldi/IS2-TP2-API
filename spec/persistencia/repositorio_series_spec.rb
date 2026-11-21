require 'integration_helper'
require_relative '../../proveedores/proveedor_fecha_hora_real'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/serie'
require_relative '../../persistencia/repositorio_series'

describe RepositorioSeries do
  let(:proveedor_fecha) { ProveedorFechaHoraReal.new }
  let(:repositorio) { RepositorioSeries.new }

  it 'deberia guardar y asignar id si la serie es nueva' do
    serie = Serie.new('S1', 'Chernobyl', 'Drama', 1999)
    repositorio.save(serie)
    expect(serie.id).not_to be_nil
  end

  it 'deberia recuperar la serie' do
    cantidad_de_series_iniciales = repositorio.all.size
    serie = Serie.new('S1', 'Chernobyl', 'Drama', 1999)
    repositorio.save(serie)
    expect(repositorio.all.size).to be(cantidad_de_series_iniciales + 1)
  end

  it 'deberia recuperar la serie con capitulos' do
    serie = Serie.new('S1', 'Chernobyl', 'Drama', 1999)
    capitulo1 = Capitulo.new('C1', 1)
    capitulo2 = Capitulo.new('C2', 2)
    serie.agregar_capitulo(capitulo1, 1, proveedor_fecha.obtener_fecha_hora)
    serie.agregar_capitulo(capitulo2, 1, proveedor_fecha.obtener_fecha_hora)
    repositorio.save(serie)
    serie_recuperada = repositorio.find(serie.id)
    expect(serie_recuperada.capitulos_temporada(1).size).to eq(2)
    codigos = serie_recuperada.capitulos_temporada(1).values.map(&:codigo)
    expect(codigos).to contain_exactly('C1', 'C2')
  end

  it 'deberia recuperar la serie por codigo' do
    serie = Serie.new('S1', 'Chernobyl', 'Drama', 1999)
    repositorio.save(serie)
    serie_recuperada = repositorio.buscar_por_codigo('S1')
    expect(serie_recuperada).not_to be_nil
    expect(serie_recuperada.codigo).to eq('S1')
  end
end
