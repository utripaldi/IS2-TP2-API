require_relative './calificacion'
require_relative './catalogo'
require_relative './interacciones'
require_relative './errores'
require_relative './gestor_visualizaciones'
require_relative './sugerencias_likes'
require_relative './sugerencias_clima'
require_relative './reporte_calificaciones'

class Sistema
  LIMITE_SUGERENCIAS = 5
  LIMITE_NOVEDADES = 5

  attr_reader :notificador, :sugerencias_likes, :sugerencias_clima,
              :proveedor_clima, :algoritmos_sugerencias, :catalogo, :interacciones

  def initialize(repositorio_usuarios, catalogo, interacciones, notificador, proveedor_clima)
    @repositorio_usuarios = repositorio_usuarios
    @catalogo = catalogo
    @interacciones = interacciones
    @notificador = notificador
    @gestor_visualizaciones = GestorVisualizaciones.new(
      repositorio_usuarios, catalogo, interacciones.visualizaciones, notificador
    )
    @sugerencias_likes = SugerenciasLikes.new(@catalogo, interacciones.visualizaciones,
                                              interacciones)
    @sugerencias_clima = SugerenciasClima.new(@catalogo, interacciones.visualizaciones,
                                              proveedor_clima)
    @algoritmos_sugerencias = { 'likes' => @sugerencias_likes, 'clima' => @sugerencias_clima }
    @algoritmo_forzado = nil
  end

  def reset
    @repositorio_usuarios.delete_all
    @catalogo.reset
    @interacciones.reset
    @algoritmo_forzado = nil
  end

  def crear_usuario(email, nombre, chat_id, username)
    raise UsuarioExistenteError if @repositorio_usuarios.buscar_por_email(email)

    usuario = Usuario.new(email, nombre, chat_id, username)
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def crear_pelicula(pelicula)
    @catalogo.agregar_pelicula(pelicula)
  end

  def registrar_capitulo_miniserie(capitulo)
    @catalogo.agregar_capitulo_miniserie(capitulo)
  end

  def registrar_capitulo_serie(capitulo)
    @catalogo.agregar_capitulo_serie(capitulo)
  end

  def registrar_visualizacion(email, codigo_contenido)
    @gestor_visualizaciones.registrar(email, codigo_contenido)
  end

  def registrar_calificacion(chat_id, codigo_conten, puntaje)
    usuario = @repositorio_usuarios.buscar_por_chat_id(chat_id.to_s)
    raise UsuarioInexistenteError if usuario.nil?

    @interacciones.registrar_calificacion(usuario, codigo_conten, puntaje)
  end

  def buscar_usuario_por_chat_id(chat_id)
    @repositorio_usuarios.buscar_por_chat_id(chat_id)
  end

  def usuarios
    @repositorio_usuarios.all
  end

  def peliculas
    @catalogo.repositorio_peliculas.all
  end

  def miniseries
    @catalogo.repositorio_miniseries.all
  end

  def series
    @catalogo.repositorio_series.all
  end

  def detalle_contenido(codigo)
    @catalogo.detalle_contenido(codigo)
  end

  def forzar_algoritmo_sugerencias(algoritmo)
    @algoritmo_forzado = algoritmo
  end

  def forzar_clima(proveedor_clima)
    @sugerencias_clima.proveedor_clima = proveedor_clima
  end

  def forzar_fecha_hora(proveedor_fecha)
    @catalogo.proveedor_fecha = proveedor_fecha
  end

  def obtener_sugerencias(email)
    usuario = @repositorio_usuarios.buscar_por_email(email)
    raise UsuarioInexistenteError if usuario.nil?

    sugerencias = []
    algoritmos_sugerencias_ordenados.each do |algoritmo|
      sugerencias = algoritmo.sugerir(usuario, LIMITE_SUGERENCIAS)
      break if sugerencias.any?
    end
    sugerencias
  end

  def obtener_novedades
    @catalogo.obtener_novedades(LIMITE_NOVEDADES)
  end

  def reporte_calificaciones
    ReporteCalificaciones.new(@catalogo, @interacciones)
  end

  private

  def algoritmos_sugerencias_ordenados
    return @algoritmos_sugerencias.values.shuffle unless @algoritmo_forzado

    elegido = @algoritmos_sugerencias.fetch(@algoritmo_forzado)
    [elegido] + (@algoritmos_sugerencias.values - [elegido])
  end
end
