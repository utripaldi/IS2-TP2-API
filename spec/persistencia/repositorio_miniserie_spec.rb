require 'integration_helper'
require_relative '../../proveedores/proveedor_fecha_hora_real'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/miniserie'
require_relative '../../persistencia/repositorio_miniseries'

describe RepositorioMiniseries do
  let(:proveedor_fecha) { ProveedorFechaHoraReal.new }
  let(:repositorio) { RepositorioMiniseries.new }

  it 'deberia guardar y asignar id si la miniserie es nueva' do
    miniserie = Miniserie.new('MS1', 'Chernobyl', 'Drama', 1999)
    repositorio.save(miniserie)
    expect(miniserie.id).not_to be_nil
  end

  it 'deberia recuperar la miniserie' do
    cantidad_de_miniseries_iniciales = repositorio.all.size
    miniserie = Miniserie.new('MS1', 'Chernobyl', 'Drama', 1999)
    repositorio.save(miniserie)
    expect(repositorio.all.size).to be(cantidad_de_miniseries_iniciales + 1)
  end

  it 'deberia recuperar la miniserie con capitulos' do
    miniserie = Miniserie.new('MS1', 'Chernobyl', 'Drama', 1999)
    capitulo1 = Capitulo.new('C1', 1)
    capitulo2 = Capitulo.new('C2', 2)
    miniserie.agregar_capitulo(capitulo1, proveedor_fecha.obtener_fecha_hora)
    miniserie.agregar_capitulo(capitulo2, proveedor_fecha.obtener_fecha_hora)
    repositorio.save(miniserie)
    miniserie_recuperada = repositorio.find(miniserie.id)
    expect(miniserie_recuperada.capitulos.size).to eq(2)
    codigos = miniserie_recuperada.capitulos.values.map(&:codigo)
    expect(codigos).to contain_exactly('C1', 'C2')
  end

  it 'deberia recuperar la miniserie por codigo' do
    miniserie = Miniserie.new('MS1', 'Chernobyl', 'Drama', 1999)
    repositorio.save(miniserie)
    miniserie_recuperada = repositorio.buscar_por_codigo('MS1')
    expect(miniserie_recuperada).not_to be_nil
    expect(miniserie_recuperada.codigo).to eq('MS1')
  end
end
