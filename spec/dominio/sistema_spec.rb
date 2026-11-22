require 'spec_helper'
require_relative '../../dominio/sistema'
require_relative '../../dominio/interacciones'
require_relative '../../dominio/calificacion'
require_relative '../../dominio/detalle_pelicula'
require_relative '../../dominio/detalle_miniserie'
require_relative '../../dominio/detalle_serie'
require_relative '../../dominio/visualizacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/errores'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/capitulo_nuevo'
require_relative '../../adaptadores/mapeador_pelicula'
require_relative '../../dominio/serie'
require_relative '../../dominio/temporada'
require_relative '../../proveedores/proveedor_fecha_hora_real'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_peliculas'
require_relative '../../persistencia/repositorio_miniseries'
require_relative '../../persistencia/repositorio_capitulos'
require_relative '../../persistencia/repositorio_series'
require_relative '../../persistencia/repositorio_visualizaciones'
require_relative '../../persistencia/repositorio_calificaciones'
require_relative '../../notificacion/notificador'

describe 'Sistema' do
  let(:usuario_repositorio) { instance_double(RepositorioUsuarios) }
  let(:pelicula_repositorio) { instance_double(RepositorioPeliculas) }
  let(:miniserie_repositorio) { instance_double(RepositorioMiniseries) }
  let(:capitulo_repositorio) { instance_double(RepositorioCapitulos) }
  let(:serie_repositorio) { instance_double(RepositorioSeries) }
  let(:visualizacion_repositorio) { instance_double(RepositorioVisualizaciones) }
  let(:calificacion_repositorio) { instance_double(RepositorioCalificaciones) }
  let(:notificador) { instance_double(Notificador) }
  let(:proveedor_clima) { instance_double('ProveedorClimaOpenMeteo') }
  let(:proveedor_fecha) { ProveedorFechaHoraReal.new }
  let(:catalogo) do
    Catalogo.new(pelicula_repositorio, capitulo_repositorio,
                 miniserie_repositorio, serie_repositorio, proveedor_fecha)
  end
  let(:interacciones) do
    Interacciones.new(visualizacion_repositorio, calificacion_repositorio)
  end
  let(:sistema) do
    Sistema.new(usuario_repositorio, catalogo, interacciones,
                notificador, proveedor_clima)
  end

  it 'deberia crear un usuario con nombre, email, chat_id y username' do
    allow(usuario_repositorio).to receive(:save).and_return(true)
    allow(usuario_repositorio).to receive(:buscar_por_email)
      .with('juan@mail.com')
      .and_return(nil)

    usuario = sistema.crear_usuario('juan@mail.com', 'Juan', '123456', '@juan')

    expect(usuario.nombre).to eq('Juan')
    expect(usuario.email).to eq('juan@mail.com')
    expect(usuario.chat_id).to eq('123456')
    expect(usuario.username).to eq('@juan')
    expect(usuario_repositorio).to have_received(:save).with(usuario)
  end

  it 'deberia rechazar el registro si el mail ya existe' do
    usuario_existente = Usuario.new('juan@mail.com', 'Juan', '123456', '@juan')
    allow(usuario_repositorio).to receive(:buscar_por_email)
      .with('juan@mail.com')
      .and_return(usuario_existente)
    allow(usuario_repositorio).to receive(:save)

    expect do
      sistema.crear_usuario('juan@mail.com', 'Juan', '123456', '@juan')
    end.to raise_error(UsuarioExistenteError)

    expect(usuario_repositorio).not_to have_received(:save)
  end

  it 'deberia buscar un usuario por chat_id' do
    usuario = Usuario.new('juan@mail.com', 'Juan', '123456', '@juan')
    allow(usuario_repositorio).to receive(:buscar_por_chat_id)
      .with('123456')
      .and_return(usuario)

    resultado = sistema.buscar_usuario_por_chat_id('123456')

    expect(resultado).to eq(usuario)
  end

  it 'deberia devolver nil si el usuario no existe por chat_id' do
    allow(usuario_repositorio).to receive(:buscar_por_chat_id)
      .with('inexistente')
      .and_return(nil)

    resultado = sistema.buscar_usuario_por_chat_id('inexistente')

    expect(resultado).to be_nil
  end

  it 'deberia crear una pelicula con codigo, titulo, genero y año' do
    allow(pelicula_repositorio).to receive(:save).and_return(true)
    allow(pelicula_repositorio).to receive(:buscar_por_codigo).with('P1')

    pelicula = Pelicula.new('P1', 'Inception', 'Drama', 2010)

    expect(sistema.crear_pelicula(pelicula)).to eq('P1')
  end

  it 'deberia omitir peliculas con codigo duplicado' do
    allow(pelicula_repositorio).to receive(:save).and_return(true)
    allow(pelicula_repositorio).to receive(:buscar_por_codigo)
      .with('P1')
      .and_return(Pelicula.new('P1', 'Inception', 'Drama', 2010))
    allow(pelicula_repositorio).to receive(:buscar_por_codigo).with('P2')

    expect(sistema.crear_pelicula(Pelicula.new('P1', 'Inception', 'Drama', 2010))).to be_nil
    expect(sistema.crear_pelicula(Pelicula.new('P2', 'The Matrix', 'Sci-Fi', 1999))).to eq('P2')
  end

  it 'deberia omitir peliculas con datos incompletos' do
    allow(pelicula_repositorio).to receive(:save).and_return(true)
    allow(pelicula_repositorio).to receive(:buscar_por_codigo).with('P1')
    allow(pelicula_repositorio).to receive(:buscar_por_codigo).with('P2')

    datos_validos = {codigo: 'P1', titulo: 'Inception', genero: 'Drama', anio: 2010}
    datos_invalidos = [
      {codigo: '', titulo: 'Inception', genero: 'Sci-Fi', anio: 1999},
      {codigo: 'P2', titulo: '', genero: 'Sci-Fi', anio: 1999},
      {codigo: 'P2', titulo: 'Inception', genero: '', anio: 1999},
      {codigo: 'P2', titulo: 'Inception', genero: 'Sci-Fi', anio: nil}
    ]

    expect(MapeadorPelicula.desde_json(datos_validos)).to be_a(Pelicula)
    datos_invalidos.each { |datos| expect(MapeadorPelicula.desde_json(datos)).to be_nil }
  end

  it 'deberia devolver todos los usuarios' do
    usuario1 = Usuario.new('juan@mail.com', 'Juan', '123456', '@juan')
    usuario2 = Usuario.new('carlos@mail.com', 'Carlos', '8392839', '@carlos')
    allow(usuario_repositorio).to receive(:all).and_return([usuario1, usuario2])
    usuarios_recuperados = sistema.usuarios
    expect(usuarios_recuperados).to contain_exactly(usuario1, usuario2)
  end

  it 'deberia devolver todas las peliculas' do
    pelicula1 = Pelicula.new('P1', 'Titanic', 'Drama', 2000)
    pelicula2 = Pelicula.new('P2', 'Inception', 'Drama', 2010)
    allow(pelicula_repositorio).to receive(:all).and_return([pelicula1, pelicula2])
    peliculas_recuperadas = sistema.peliculas
    expect(peliculas_recuperadas).to contain_exactly(pelicula1, pelicula2)
  end

  it 'deberia registrar los capitulos de una miniserie' do
    allow(miniserie_repositorio).to receive(:save).and_return(true)
    allow(capitulo_repositorio).to receive(:buscar_por_codigo).with('CAP1')
    allow(capitulo_repositorio).to receive(:buscar_por_codigo).with('CAP2')
    allow(miniserie_repositorio).to receive(:buscar_por_codigo).with('M1')
    allow(miniserie_repositorio).to receive(:buscar_por_codigo).with('M2')

    capitulo1 = CapituloNuevo.new(
      codigo_contenido: 'M1', titulo: 'Miniserie 1', genero: 'Drama', anio: 2020,
      capitulo: Capitulo.new('CAP1', 1)
    )
    capitulo2 = CapituloNuevo.new(
      codigo_contenido: 'M2', titulo: 'Miniserie 2', genero: 'Drama', anio: 2020,
      capitulo: Capitulo.new('CAP2', 1)
    )

    expect(sistema.registrar_capitulo_miniserie(capitulo1)).to eq('CAP1')
    expect(sistema.registrar_capitulo_miniserie(capitulo2)).to eq('CAP2')
  end

  it 'deberia devolver todas las miniseries' do
    miniserie1 = Miniserie.new('M1', 'Titanic', 'Drama', 2000)
    miniserie1.agregar_capitulo(Capitulo.new('C1', 1), proveedor_fecha.obtener_fecha_hora)
    miniserie2 = Miniserie.new('M2', 'Inception', 'Drama', 2010)
    miniserie2.agregar_capitulo(Capitulo.new('C2', 1), proveedor_fecha.obtener_fecha_hora)
    allow(miniserie_repositorio).to receive(:all).and_return([miniserie1, miniserie2])
    expect(sistema.miniseries).to eq([miniserie1, miniserie2])
  end

  it 'deberia devolver la busqueda del detalle del contenido al catalogo' do
    detalle = DetallePelicula.new(titulo: 'Inception')
    allow(catalogo).to receive(:detalle_contenido).with('P1').and_return(detalle)

    expect(sistema.detalle_contenido('P1')).to eq(detalle)
  end

  it 'deberia devolver la busqueda del detalle de una miniserie al catalogo' do
    detalle = DetalleMiniserie.new(titulo: 'Stranger Things', capitulo: 2)
    allow(catalogo).to receive(:detalle_contenido).with('EP2').and_return(detalle)

    expect(sistema.detalle_contenido('EP2')).to eq(detalle)
  end

  it 'deberia devolver la busqueda del detalle de una serie al catalogo' do
    detalle = DetalleSerie.new(titulo: 'Friends', capitulo: 3, temporada: 1)
    allow(catalogo).to receive(:detalle_contenido).with('EP3').and_return(detalle)

    expect(sistema.detalle_contenido('EP3')).to eq(detalle)
  end

  it 'deberia registrar una visualizacion de pelicula y notificar al usuario' do
    usuario = Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos')
    pelicula = Pelicula.new('P1', 'Inception', 'Ficción', 2010)
    allow(usuario_repositorio).to receive(:buscar_por_email)
      .with('carlos@test.com')
      .and_return(usuario)
    allow(pelicula_repositorio).to receive(:all).and_return([pelicula])
    allow(miniserie_repositorio).to receive(:all).and_return([])
    allow(serie_repositorio).to receive(:all).and_return([])
    allow(visualizacion_repositorio).to receive(:save)
    allow(notificador).to receive(:notificar_visualizacion)

    visualizacion = sistema.registrar_visualizacion('carlos@test.com', 'P1')

    expect(visualizacion.usuario).to eq(usuario)
    expect(visualizacion.contenido).to eq(pelicula)
    expect(visualizacion_repositorio).to have_received(:save).with(visualizacion)
    expect(notificador).to have_received(:notificar_visualizacion)
      .with(usuario, 'Inception', 'P1')
  end

  it 'deberia registrar una visualizacion de miniserie y notificar titulo y capitulo' do
    usuario = Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos')
    miniserie = Miniserie.new('MS1', 'Stranger Things', 'Drama', 2019)
    capitulo = Capitulo.new('EP2', 2)
    miniserie.agregar_capitulo(capitulo, proveedor_fecha.obtener_fecha_hora)
    allow(usuario_repositorio).to receive(:buscar_por_email)
      .with('carlos@test.com')
      .and_return(usuario)
    allow(pelicula_repositorio).to receive(:all).and_return([])
    allow(miniserie_repositorio).to receive(:all).and_return([miniserie])
    allow(serie_repositorio).to receive(:all).and_return([])
    allow(visualizacion_repositorio).to receive(:save)
    allow(notificador).to receive(:notificar_visualizacion)

    visualizacion = sistema.registrar_visualizacion('carlos@test.com', 'EP2')

    expect(visualizacion.contenido).to eq(capitulo)
    expect(notificador).to have_received(:notificar_visualizacion)
      .with(usuario, 'el capítulo 2 de Stranger Things', 'EP2')
  end

  it 'deberia registrar una visualizacion de serie y notificar titulo y capitulo' do
    usuario = Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos')
    serie = Serie.new('S1', 'Friends', 'Comedia', 2000)
    capitulo = Capitulo.new('EP3', 3)
    serie.agregar_capitulo(capitulo, 1, proveedor_fecha.obtener_fecha_hora)
    allow(usuario_repositorio).to receive(:buscar_por_email)
      .with('carlos@test.com')
      .and_return(usuario)
    allow(pelicula_repositorio).to receive(:all).and_return([])
    allow(miniserie_repositorio).to receive(:all).and_return([])
    allow(serie_repositorio).to receive(:all).and_return([serie])
    allow(visualizacion_repositorio).to receive(:save)
    allow(notificador).to receive(:notificar_visualizacion)

    visualizacion = sistema.registrar_visualizacion('carlos@test.com', 'EP3')

    expect(visualizacion.contenido).to eq(capitulo)
    expect(notificador).to have_received(:notificar_visualizacion)
      .with(usuario, 'el capítulo 3 de la temporada 1 de Friends', 'EP3')
  end

  it 'deberia rechazar la visualizacion si el usuario no existe' do
    allow(usuario_repositorio).to receive(:buscar_por_email)
      .with('inexistente@test.com')
      .and_return(nil)

    expect do
      sistema.registrar_visualizacion('inexistente@test.com', 'P1')
    end.to raise_error(UsuarioInexistenteError)
  end

  it 'deberia rechazar la visualizacion si el contenido no existe' do
    usuario = Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos')
    allow(usuario_repositorio).to receive(:buscar_por_email)
      .with('carlos@test.com')
      .and_return(usuario)
    allow(pelicula_repositorio).to receive(:all).and_return([])
    allow(miniserie_repositorio).to receive(:all).and_return([])
    allow(serie_repositorio).to receive(:all).and_return([])

    expect do
      sistema.registrar_visualizacion('carlos@test.com', 'X')
    end.to raise_error(ContenidoInexistenteError)
  end

  it 'deberia registrar una calificacion de un contenido' do
    usuario = Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos')
    pelicula = Pelicula.new('P1', 'Inception', 'Ficción', 2010)
    visualizacion = Visualizacion.new(usuario, pelicula)
    allow(usuario_repositorio).to receive(:buscar_por_chat_id)
      .with('123456')
      .and_return(usuario)
    allow(visualizacion_repositorio).to receive(:buscar_visualizacion_usuario_codigo)
      .with(usuario, 'P1')
      .and_return(visualizacion)
    allow(calificacion_repositorio).to receive(:buscar_por_visualizacion)
      .with(visualizacion)
      .and_return(nil)
    allow(calificacion_repositorio).to receive(:save)

    calificacion = sistema.registrar_calificacion('123456', 'P1', 5)

    expect(calificacion.visualizacion).to eq(visualizacion)
    expect(calificacion.puntaje).to eq(5)
    expect(calificacion_repositorio).to have_received(:save).with(calificacion)
  end

  it 'deberia rechazar la calificacion si ya existe para la visualizacion' do
    usuario = Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos')
    pelicula = Pelicula.new('P1', 'Inception', 'Ficción', 2010)
    visualizacion = Visualizacion.new(usuario, pelicula)
    calificacion_existente = Calificacion.new(visualizacion, 4)
    allow(usuario_repositorio).to receive(:buscar_por_chat_id)
      .with('123456')
      .and_return(usuario)
    allow(visualizacion_repositorio).to receive(:buscar_visualizacion_usuario_codigo)
      .with(usuario, 'P1')
      .and_return(visualizacion)
    allow(calificacion_repositorio).to receive(:buscar_por_visualizacion)
      .with(visualizacion)
      .and_return(calificacion_existente)
    allow(calificacion_repositorio).to receive(:save)

    expect do
      sistema.registrar_calificacion('123456', 'P1', 5)
    end.to raise_error(CalificacionExistenteError)

    expect(calificacion_repositorio).not_to have_received(:save)
  end

  it 'deberia rechazar la calificacion si el usuario no existe' do
    allow(usuario_repositorio).to receive(:buscar_por_chat_id)
      .with('999999')
      .and_return(nil)

    expect do
      sistema.registrar_calificacion('999999', 'P1', 5)
    end.to raise_error(UsuarioInexistenteError)
  end

  it 'deberia rechazar la calificacion si no existe la visualizacion' do
    usuario = Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos')
    allow(usuario_repositorio).to receive(:buscar_por_chat_id)
      .with('123456')
      .and_return(usuario)
    allow(visualizacion_repositorio).to receive(:buscar_visualizacion_usuario_codigo)
      .with(usuario, 'P1')
      .and_return(nil)
    allow(calificacion_repositorio).to receive(:save)

    expect do
      sistema.registrar_calificacion('123456', 'P1', 5)
    end.to raise_error(VisualizacionInexistenteError)

    expect(calificacion_repositorio).not_to have_received(:save)
  end

  it 'deberia rechazar la calificacion si el puntaje es invalido' do
    usuario = Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos')
    pelicula = Pelicula.new('P1', 'Inception', 'Ficción', 2010)
    visualizacion = Visualizacion.new(usuario, pelicula)
    allow(usuario_repositorio).to receive(:buscar_por_chat_id)
      .with('123456')
      .and_return(usuario)
    allow(visualizacion_repositorio).to receive(:buscar_visualizacion_usuario_codigo)
      .with(usuario, 'P1')
      .and_return(visualizacion)
    allow(calificacion_repositorio).to receive(:buscar_por_visualizacion)
      .with(visualizacion)
      .and_return(nil)

    expect do
      sistema.registrar_calificacion('123456', 'P1', 6)
    end.to raise_error(DatoInvalidoError)
  end

  describe '#obtener_sugerencias' do
    let(:usuario) { Usuario.new('juan@test.com', 'Juan', '1001', '@juan') }

    it 'rechaza el pedido si el usuario no existe' do
      allow(usuario_repositorio).to receive(:buscar_por_email)
        .with('fantasma@test.com')
        .and_return(nil)

      expect do
        sistema.obtener_sugerencias('fantasma@test.com')
      end.to raise_error(UsuarioInexistenteError)
    end

    it 'devuelve las sugerencias de SugerenciasLikes cuando esta fijado en likes' do
      allow(usuario_repositorio).to receive(:buscar_por_email)
        .with('juan@test.com')
        .and_return(usuario)

      sistema.forzar_algoritmo_sugerencias('likes')

      sugerencias_mock = [{ codigo: 'P1', titulo: 'Inception', likes: 2 }]
      allow(sistema.sugerencias_likes).to receive(:sugerir)
        .with(usuario, 5)
        .and_return(sugerencias_mock)

      resultado = sistema.obtener_sugerencias('juan@test.com')
      expect(resultado).to eq(sugerencias_mock)
    end

    it 'devuelve las sugerencias de SugerenciasClima cuando esta fijado en clima' do
      allow(usuario_repositorio).to receive(:buscar_por_email)
        .with('juan@test.com')
        .and_return(usuario)

      sistema.forzar_algoritmo_sugerencias('clima')
      sugerencias_mock = [{ codigo: 'P2', titulo: 'Rainy Day', tipo: 'pelicula',
                            clima: 'despejado' }]
      allow(sistema.sugerencias_clima).to receive(:sugerir)
        .with(usuario, 5)
        .and_return(sugerencias_mock)

      resultado = sistema.obtener_sugerencias('juan@test.com')
      expect(resultado).to eq(sugerencias_mock)
    end

    it 'usa otro algoritmo si clima devuelve una lista vacia' do
      allow(usuario_repositorio).to receive(:buscar_por_email)
        .with('juan@test.com')
        .and_return(usuario)

      sistema.forzar_algoritmo_sugerencias('clima')
      allow(sistema.sugerencias_clima).to receive(:sugerir)
        .with(usuario, 5)
        .and_return([])

      sugerencias_mock = [{ codigo: 'P2', titulo: 'Matrix', likes: 1 }]
      allow(sistema.sugerencias_likes).to receive(:sugerir)
        .with(usuario, 5)
        .and_return(sugerencias_mock)

      resultado = sistema.obtener_sugerencias('juan@test.com')

      expect(resultado).to eq(sugerencias_mock)
      expect(sistema.sugerencias_likes).to have_received(:sugerir).with(usuario, 5)
    end

    it 'usa otro algoritmo si likes devuelve una lista vacia' do
      allow(usuario_repositorio).to receive(:buscar_por_email)
        .with('juan@test.com')
        .and_return(usuario)

      sistema.forzar_algoritmo_sugerencias('likes')
      allow(sistema.sugerencias_likes).to receive(:sugerir)
        .with(usuario, 5)
        .and_return([])

      sugerencias_mock = [{ codigo: 'P1', titulo: 'Inception', tipo: 'pelicula',
                            clima: 'despejado' }]
      allow(sistema.sugerencias_clima).to receive(:sugerir)
        .with(usuario, 5)
        .and_return(sugerencias_mock)

      expect(sistema.obtener_sugerencias('juan@test.com')).to eq(sugerencias_mock)
    end

    it 'prueba las alternativas hasta encontrar sugerencias sin repetir la elegida' do
      allow(usuario_repositorio).to receive(:buscar_por_email)
        .with('juan@test.com')
        .and_return(usuario)

      estrategia_extra = instance_double('EstrategiaExtra')
      sistema.algoritmos_sugerencias['extra'] = estrategia_extra
      sistema.forzar_algoritmo_sugerencias('likes')

      allow(sistema.sugerencias_likes).to receive(:sugerir)
        .with(usuario, 5)
        .and_return([])
      allow(sistema.sugerencias_clima).to receive(:sugerir)
        .with(usuario, 5)
        .and_return([])
      sugerencias_mock = [{ codigo: 'P9', titulo: 'Extra' }]
      allow(estrategia_extra).to receive(:sugerir)
        .with(usuario, 5)
        .and_return(sugerencias_mock)

      resultado = sistema.obtener_sugerencias('juan@test.com')

      expect(resultado).to eq(sugerencias_mock)
      expect(sistema.sugerencias_likes).to have_received(:sugerir).once
    end

    it 'permite seleccionar una estrategia distinta si esta forzada o registrada' do
      allow(usuario_repositorio).to receive(:buscar_por_email)
        .with('juan@test.com')
        .and_return(usuario)

      estrategia_clima = instance_double('SugerenciasClima')
      sistema.algoritmos_sugerencias['clima'] = estrategia_clima
      sistema.forzar_algoritmo_sugerencias('clima')

      sugerencias_clima = [{ codigo: 'P2', titulo: 'Rainy Day' }]
      expect(estrategia_clima).to receive(:sugerir)
        .with(usuario, 5)
        .and_return(sugerencias_clima)

      expect(sistema.obtener_sugerencias('juan@test.com')).to eq(sugerencias_clima)
    end
  end

  describe '#obtener_novedades' do
    it 'delega en catalogo con el limite de novedades configurado' do
      novedades_mock = instance_double('Novedades')
      allow(catalogo).to receive(:obtener_novedades)
        .with(Sistema::LIMITE_NOVEDADES)
        .and_return(novedades_mock)

      expect(sistema.obtener_novedades).to eq(novedades_mock)
    end
  end

  describe '#reporte_calificaciones' do
    it 'deberia instanciar y devolver ReporteCalificaciones' do
      reporte_mock = instance_double(ReporteCalificaciones)
      allow(ReporteCalificaciones).to receive(:new).with(catalogo, interacciones)
                                                   .and_return(reporte_mock)

      expect(sistema.reporte_calificaciones).to eq(reporte_mock)
    end
  end
end
