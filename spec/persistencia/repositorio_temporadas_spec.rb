require 'integration_helper'
require_relative '../../proveedores/proveedor_fecha_hora_real'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/temporada'
require_relative '../../persistencia/repositorio_temporadas'
require_relative '../../persistencia/repositorio_miniseries'

describe RepositorioTemporadas do
  let(:proveedor_fecha) { ProveedorFechaHoraReal.new }
  let(:repositorio) { RepositorioTemporadas.new }
  let(:repositorio_miniseries) { RepositorioMiniseries.new }
  let(:miniserie) { Miniserie.new('MS1', 'Chernobyl', 'Drama', 2019) }

  before do
    repositorio_miniseries.save(miniserie)
  end

  it 'deberia guardar y asignar id si la temporada es nueva' do
    temporada = Temporada.new(2)

    repositorio.save(temporada, contenido: miniserie)

    expect(temporada.id).not_to be_nil
  end

  it 'deberia recuperar las temporadas con sus capitulos' do
    capitulo = Capitulo.new('C1', 1)
    miniserie.agregar_capitulo(capitulo, proveedor_fecha.obtener_fecha_hora)
    repositorio_miniseries.save(miniserie)

    temporada = repositorio.buscar_por_contenido('Miniserie', miniserie.id).first
    capitulo_recuperado = temporada.capitulos['C1']

    expect(temporada.capitulos.keys).to contain_exactly('C1')
    expect(capitulo_recuperado).to have_attributes(
      codigo: 'C1',
      numero: 1,
      temporada_id: temporada.id
    )
  end
end
