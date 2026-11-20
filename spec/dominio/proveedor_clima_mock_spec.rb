require 'spec_helper'
require_relative '../../proveedores/proveedor_clima_mock'

describe ProveedorClimaMock do
  subject(:proveedor) { described_class.new }

  it 'usa un pronostico despejado por defecto' do
    expect(proveedor.obtener_pronostico.despejado?).to be true
  end

  it 'permite forzar lluvia de 3 dias y obtener el pronostico' do
    proveedor.forzar(:lluvia_3_dias)
    expect(proveedor.obtener_pronostico.lluvia_tres_dias?).to be true
  end

  it 'permite forzar lluvia de 2 dias usando string' do
    proveedor.forzar('lluvia_2_dias')
    expect(proveedor.obtener_pronostico.lluvia_dos_dias?).to be true
  end

  it 'permite forzar lluvia solo hoy' do
    proveedor.forzar(:lluvia_hoy)
    expect(proveedor.obtener_pronostico.solo_llueve_hoy?).to be true
  end

  it 'permite forzar dia despejado' do
    proveedor.forzar(:despejado)
    expect(proveedor.obtener_pronostico.despejado?).to be true
  end

  it 'falla al forzar una situacion invalida' do
    expect { proveedor.forzar(:invalido) }.to raise_error(KeyError)
  end
end
