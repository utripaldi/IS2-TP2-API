require_relative '../../dominio/sugerencias_detallada'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/detalles_omdb'
require_relative '../../dominio/usuario'

describe SugerenciasDetallada do
  let(:catalogo) { instance_double('Catalogo') }
  let(:repositorio_visualizaciones) { instance_double('RepositorioVisualizaciones') }
  let(:proveedor_omdb) { instance_double('ProveedorOmdb') }
  let(:usuario) { Usuario.new('juan@test.com', 'Juan', '1001', '@juan') }
  let(:estrategia) { described_class.new(catalogo, repositorio_visualizaciones, proveedor_omdb) }

  let(:pelicula1) { Pelicula.new('P1', 'Parasite', 'Drama', 2019) }
  let(:detalles_parasite) do
    DetallesOmdb.new(
      director: 'Bong Joon Ho',
      actores: 'Song Kang-ho',
      sinopsis: 'Comedia negra y thriller social.'
    )
  end

  before do
    allow(repositorio_visualizaciones).to receive(:buscar_por_usuario).with(usuario).and_return([])
  end

  it 'devuelve array vacio si no hay contenidos en el catalogo' do
    allow(catalogo).to receive(:todos_los_contenidos).and_return([])

    expect(estrategia.sugerir(usuario)).to eq([])
  end

  it 'descarta contenidos totalmente visualizados por el usuario' do
    visualizacion_mock = double('Visualizacion', contenido: double('Contenido', codigo: 'P1'))
    allow(repositorio_visualizaciones).to receive(:buscar_por_usuario)
      .with(usuario).and_return([visualizacion_mock])
    allow(catalogo).to receive(:todos_los_contenidos).and_return([pelicula1])

    expect(estrategia.sugerir(usuario)).to eq([])
  end

  it 'devuelve una sugerencia detallada enriquecida con OMDB' do
    allow(catalogo).to receive(:todos_los_contenidos).and_return([pelicula1])
    allow(proveedor_omdb).to receive(:obtener_detalles)
      .with('Parasite').and_return(detalles_parasite)

    resultado = estrategia.sugerir(usuario)

    expect(resultado.size).to eq(1)
    sugerencia = resultado.first
    expect(sugerencia).to be_a(SugerenciaDetallada)
    expect(sugerencia.titulo).to eq('Parasite')
    expect(sugerencia.director).to eq('Bong Joon Ho')
    expect(sugerencia.actores).to eq('Song Kang-ho')
    expect(sugerencia.sinopsis).to eq('Comedia negra y thriller social.')
  end

  it 'devuelve vacio si el contenido elegido no se encuentra en OMDB' do
    allow(catalogo).to receive(:todos_los_contenidos).and_return([pelicula1])
    allow(proveedor_omdb).to receive(:obtener_detalles).with('Parasite').and_return(nil)

    expect(estrategia.sugerir(usuario)).to eq([])
  end
end
