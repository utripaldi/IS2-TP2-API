require_relative '../../proveedores/proveedor_omdb_mock'

describe ProveedorOmdbMock do
  let(:proveedor) { described_class.new }

  it 'devuelve nil si el titulo no fue registrado' do
    expect(proveedor.obtener_detalles('Inception')).to be_nil
  end

  it 'devuelve los detalles registrados ignorando mayusculas y espacios' do
    proveedor.registrar('Inception',
                        director: 'Christopher Nolan',
                        actores: 'Leonardo DiCaprio',
                        sinopsis: 'Robo de sueños')

    detalles = proveedor.obtener_detalles('  inception  ')
    expect(detalles).not_to be_nil
    expect(detalles.director).to eq('Christopher Nolan')
    expect(detalles.actores).to eq('Leonardo DiCaprio')
    expect(detalles.sinopsis).to eq('Robo de sueños')
  end
end

