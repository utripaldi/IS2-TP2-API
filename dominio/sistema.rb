require_relative './catalogo'
require_relative './mensajes'
require_relative './visualizacion'

class Sistema
  attr_reader :notificador

  def initialize(repositorio_usuarios, repositorio_peliculas, # rubocop:disable Metrics/ParameterLists
                 repositorio_miniseries, repositorio_capitulos, repositorio_series,
                 repositorio_visualizaciones, notificador = nil)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_miniseries = repositorio_miniseries
    @repositorio_capitulos = repositorio_capitulos
    @repositorio_series = repositorio_series
    @repositorio_visualizaciones = repositorio_visualizaciones
    @notificador = notificador
    @catalogo = Catalogo.new(repositorio_peliculas, repositorio_capitulos, repositorio_miniseries,
                             repositorio_series)
  end

  def reset
    @repositorio_visualizaciones.delete_all
    @repositorio_usuarios.delete_all
    @repositorio_peliculas.delete_all
    @repositorio_capitulos.delete_all
    @repositorio_miniseries.delete_all
    @repositorio_series.delete_all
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
    usuario = @repositorio_usuarios.buscar_por_email(email)
    raise UsuarioInexistenteError unless usuario

    contenido = @catalogo.buscar_por_codigo(codigo_contenido)
    raise ContenidoInexistenteError unless contenido

    visualizacion = Visualizacion.new(usuario, contenido)
    @repositorio_visualizaciones.save(visualizacion)
    @notificador.notificar_visualizacion(usuario,
                                         Mensajes.registro_visualizacion(
                                           usuario, contenido, @catalogo.titulo_para(contenido)
                                         ))

    visualizacion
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
end
