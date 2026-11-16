require_relative './calificacion'
require_relative './catalogo'
require_relative './errores'
require_relative './gestor_visualizaciones'
require_relative './sugerencias_likes'

class Sistema
  LIMITE_SUGERENCIAS = 5

  attr_reader :notificador, :sugerencias_likes, :algoritmos_sugerencias

  def initialize(repositorio_usuarios, repositorio_peliculas, # rubocop:disable Metrics/ParameterLists
                 repositorio_miniseries, repositorio_capitulos, repositorio_series,
                 repositorio_visualizaciones, notificador, repositorio_calificaciones)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_miniseries = repositorio_miniseries
    @repositorio_capitulos = repositorio_capitulos
    @repositorio_series = repositorio_series
    @repositorio_visualizaciones = repositorio_visualizaciones
    @repositorio_calificaciones = repositorio_calificaciones
    @notificador = notificador
    @catalogo = Catalogo.new(repositorio_peliculas, repositorio_capitulos, repositorio_miniseries,
                             repositorio_series)
    @gestor_visualizaciones = GestorVisualizaciones.new(
      repositorio_usuarios, repositorio_peliculas, repositorio_miniseries,
      repositorio_series, repositorio_visualizaciones, notificador
    )
    @sugerencias_likes = SugerenciasLikes.new(@catalogo, repositorio_visualizaciones,
                                              repositorio_calificaciones)
    @algoritmos_sugerencias = { 'likes' => @sugerencias_likes }
    @algoritmo_forzado = nil
  end

  def reset
    @repositorio_calificaciones.delete_all
    @repositorio_visualizaciones.delete_all
    @repositorio_usuarios.delete_all
    @repositorio_peliculas.delete_all
    @repositorio_capitulos.delete_all
    @repositorio_miniseries.delete_all
    @repositorio_series.delete_all
    @algoritmo_forzado = nil
  end

  def crear_usuario(email, nombre, chat_id, username)
    raise UsuarioExistenteError if @repositorio_usuarios.buscar_por_email(email)

    usuario = Usuario.new(email, nombre, chat_id, username)
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def crear_peliculas(lista_peliculas)
    @catalogo.agregar_peliculas(lista_peliculas)
  end

  def registrar_capitulos_miniserie(lista_capitulos_miniseries)
    @catalogo.agregar_capitulos_miniserie(lista_capitulos_miniseries)
  end

  def registrar_capitulos_serie(lista_capitulos_series)
    @catalogo.agregar_capitulos_serie(lista_capitulos_series)
  end

  def registrar_visualizacion(email, codigo_contenido)
    @gestor_visualizaciones.registrar(email, codigo_contenido)
  end

  def registrar_calificacion(chat_id, codigo_conten, puntaje)
    usuario = @repositorio_usuarios.buscar_por_chat_id(chat_id.to_s)
    raise UsuarioInexistenteError if usuario.nil?

    visualizacion = @repositorio_visualizaciones.buscar_visualizacion_usuario_codigo(usuario,
                                                                                     codigo_conten)
    raise VisualizacionInexistenteError if visualizacion.nil?

    calificacion_existente = @repositorio_calificaciones.buscar_por_visualizacion(visualizacion)
    raise CalificacionExistenteError if calificacion_existente

    calificacion = Calificacion.new(visualizacion, puntaje)
    @repositorio_calificaciones.save(calificacion)
    calificacion
  end

  def buscar_usuario_por_chat_id(chat_id)
    @repositorio_usuarios.buscar_por_chat_id(chat_id)
  end

  def usuarios
    @repositorio_usuarios.all
  end

  def peliculas
    @repositorio_peliculas.all
  end

  def miniseries
    @repositorio_miniseries.all
  end

  def detalle_contenido(codigo)
    @catalogo.detalle_contenido(codigo)
  end

  def forzar_algoritmo_sugerencias(algoritmo)
    @algoritmo_forzado = algoritmo
  end

  def obtener_sugerencias(email)
    usuario = @repositorio_usuarios.buscar_por_email(email)
    raise UsuarioInexistenteError if usuario.nil?

    estrategia = seleccionar_estrategia_sugerencias
    estrategia.sugerir(usuario, LIMITE_SUGERENCIAS)
  end

  def obtener_novedades
    @catalogo.obtener_novedades
  end

  private

  def seleccionar_estrategia_sugerencias
    clave = @algoritmo_forzado || @algoritmos_sugerencias.keys.sample
    @algoritmos_sugerencias[clave]
  end
end
