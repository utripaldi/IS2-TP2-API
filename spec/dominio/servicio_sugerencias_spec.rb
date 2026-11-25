require 'spec_helper'
require_relative '../../dominio/servicio_sugerencias'
require_relative '../../dominio/usuario'
require_relative '../../dominio/errores'

describe ServicioSugerencias do
  let(:usuario_repositorio) { instance_double('RepositorioUsuarios') }
  let(:catalogo) { instance_double('Catalogo') }
  let(:visualizacion_repositorio) { instance_double('RepositorioVisualizaciones') }
  let(:calificacion_repositorio) { instance_double('RepositorioCalificaciones') }
  let(:interacciones) do
    instance_double('Interacciones', visualizaciones: visualizacion_repositorio)
  end
  let(:proveedor_clima) { instance_double('ProveedorClimaOpenMeteo') }
  let(:proveedor_omdb) { instance_double('ProveedorOmdb') }

  let(:servicio) do
    described_class.new(usuario_repositorio, catalogo, interacciones,
                        proveedor_clima, proveedor_omdb)
  end

  let(:usuario) { Usuario.new('juan@test.com', 'Juan', '1001', '@juan') }

  describe '#obtener_sugerencias' do
    it 'rechaza el pedido si el usuario no existe' do
      allow(usuario_repositorio).to receive(:buscar_por_email)
        .with('fantasma@test.com')
        .and_return(nil)

      expect do
        servicio.obtener_sugerencias('fantasma@test.com')
      end.to raise_error(UsuarioInexistenteError)
    end

    it 'devuelve las sugerencias de SugerenciasLikes cuando esta fijado en likes' do
      allow(usuario_repositorio).to receive(:buscar_por_email)
        .with('juan@test.com')
        .and_return(usuario)

      servicio.forzar_algoritmo('likes')

      sugerencias_mock = [{ codigo: 'P1', titulo: 'Inception', likes: 2 }]
      allow(servicio.sugerencias_likes).to receive(:sugerir)
        .with(usuario, 5)
        .and_return(sugerencias_mock)

      resultado = servicio.obtener_sugerencias('juan@test.com')
      expect(resultado).to eq(sugerencias_mock)
    end

    it 'devuelve las sugerencias de SugerenciasClima cuando esta fijado en clima' do
      allow(usuario_repositorio).to receive(:buscar_por_email)
        .with('juan@test.com')
        .and_return(usuario)

      servicio.forzar_algoritmo('clima')
      sugerencias_mock = [{ codigo: 'P2', titulo: 'Rainy Day', tipo: 'pelicula',
                            clima: 'despejado' }]
      allow(servicio.sugerencias_clima).to receive(:sugerir)
        .with(usuario, 5)
        .and_return(sugerencias_mock)

      resultado = servicio.obtener_sugerencias('juan@test.com')
      expect(resultado).to eq(sugerencias_mock)
    end

    it 'no busca en otros algoritmos si el algoritmo forzado devuelve una lista vacia' do
      allow(usuario_repositorio).to receive(:buscar_por_email)
        .with('juan@test.com')
        .and_return(usuario)

      servicio.forzar_algoritmo('clima')
      allow(servicio.sugerencias_clima).to receive(:sugerir)
        .with(usuario, 5)
        .and_return([])
      allow(servicio.sugerencias_likes).to receive(:sugerir)

      resultado = servicio.obtener_sugerencias('juan@test.com')

      expect(resultado).to eq([])
      expect(servicio.sugerencias_likes).not_to have_received(:sugerir)
    end

    it 'prueba las alternativas cuando ningun algoritmo esta forzado y uno devuelve vacio' do
      allow(usuario_repositorio).to receive(:buscar_por_email)
        .with('juan@test.com')
        .and_return(usuario)

      allow(servicio.sugerencias_clima).to receive(:sugerir)
        .with(usuario, 5)
        .and_return([])
      sugerencias_mock = [{ codigo: 'P2', titulo: 'Matrix', likes: 1 }]
      allow(servicio.sugerencias_likes).to receive(:sugerir)
        .with(usuario, 5)
        .and_return(sugerencias_mock)

      allow(servicio.algoritmos_sugerencias).to receive(:values)
        .and_return(double(shuffle: [servicio.sugerencias_clima, servicio.sugerencias_likes]))

      expect(servicio.obtener_sugerencias('juan@test.com')).to eq(sugerencias_mock)
    end

    it 'devuelve sugerencias detalladas cuando el algoritmo esta forzado en detallada' do
      allow(usuario_repositorio).to receive(:buscar_por_email)
        .with('juan@test.com')
        .and_return(usuario)

      estrategia_detallada = instance_double('SugerenciasDetallada')
      servicio.algoritmos_sugerencias['detallada'] = estrategia_detallada
      servicio.forzar_algoritmo('detallada')

      sugerencia_mock = instance_double('SugerenciaDetallada')
      expect(estrategia_detallada).to receive(:sugerir)
        .with(usuario, 5)
        .and_return([sugerencia_mock])

      expect(servicio.obtener_sugerencias('juan@test.com')).to eq([sugerencia_mock])
    end
  end

  describe '#forzar_clima y #forzar_omdb' do
    it 'permite actualizar el proveedor de clima y omdb' do
      nuevo_clima = instance_double('ProveedorClima')
      nuevo_omdb = instance_double('ProveedorOmdb')

      servicio.forzar_clima(nuevo_clima)
      servicio.forzar_omdb(nuevo_omdb)

      expect(servicio.proveedor_clima).to eq(nuevo_clima)
      expect(servicio.proveedor_omdb).to eq(nuevo_omdb)
    end
  end

  describe '#reset' do
    it 'restaura los proveedores recibidos y limpia el algoritmo forzado' do
      nuevo_clima = instance_double('ProveedorClima')
      nuevo_omdb = instance_double('ProveedorOmdb')

      servicio.forzar_algoritmo('likes')
      servicio.reset(nuevo_clima, nuevo_omdb)

      expect(servicio.proveedor_clima).to eq(nuevo_clima)
      expect(servicio.proveedor_omdb).to eq(nuevo_omdb)
      expect(servicio.sugerencias_clima.proveedor_clima).to eq(nuevo_clima)
      expect(servicio.sugerencias_detallada.proveedor_omdb).to eq(nuevo_omdb)
    end
  end
end
