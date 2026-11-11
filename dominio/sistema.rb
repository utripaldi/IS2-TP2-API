require_relative './catalogo'

class Sistema
  def initialize(repositorio_usuarios, repositorio_peliculas,
                 repositorio_miniseries, repositorio_capitulos, repositorio_series)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_miniseries = repositorio_miniseries
    @repositorio_capitulos = repositorio_capitulos
    @repositorio_series = repositorio_series
    @catalogo = Catalogo.new(repositorio_peliculas, repositorio_capitulos, repositorio_miniseries,
                             repositorio_series)
  end

  def reset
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
