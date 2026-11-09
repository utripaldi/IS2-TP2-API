class Sistema
  def initialize(repositorio_usuarios, repositorio_peliculas,
                 repositorio_miniseries = nil, repositorio_capitulos = nil)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_miniseries = repositorio_miniseries
    @repositorio_capitulos = repositorio_capitulos
  end

  def reset
    @repositorio_usuarios.delete_all
    @repositorio_peliculas.delete_all
    @repositorio_capitulos&.delete_all
    @repositorio_miniseries&.delete_all
  end

  def crear_usuario(email, nombre, chat_id, username)
    raise UsuarioExistenteError if @repositorio_usuarios.buscar_por_email(email)

    usuario = Usuario.new(email, nombre, chat_id, username)
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def crear_peliculas(lista_peliculas)
    cargadas = []

    lista_peliculas.each do |pelicula|
      pelicula_obj = Pelicula.new(pelicula[:codigo], pelicula[:titulo], pelicula[:genero],
                                  pelicula[:anio])

      next if @repositorio_peliculas.buscar_por_codigo(pelicula_obj.codigo)

      @repositorio_peliculas.save(pelicula_obj)
      cargadas << pelicula_obj.codigo
    rescue DatoInvalidoError
      next
    end
    cargadas
  end

  def registrar_capitulos_miniserie(lista_capitulos_miniseries)
    cargadas = []
    lista_capitulos_miniseries.each do |capitulo_datos|
      capitulo_obj = procesar_capitulo(capitulo_datos)
      cargadas << capitulo_obj.codigo if capitulo_obj
    rescue DatoInvalidoError
      next
    end
    cargadas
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

  private

  def procesar_capitulo(datos)
    codigo_cap = datos[:codigo_capitulo]
    codigo_ms = datos[:codigo_miniserie]

    return nil if @repositorio_capitulos.buscar_por_codigo(codigo_cap)

    miniserie_obj = miniserie_por_codigo(datos)
    capitulo_obj = Capitulo.new(codigo_cap, codigo_ms, datos[:numero])

    miniserie_obj.agregar_capitulo(capitulo_obj)
    @repositorio_miniseries.save(miniserie_obj)

    capitulo_obj
  end

  def miniserie_por_codigo(datos)
    miniserie_obj = @repositorio_miniseries.buscar_por_codigo(datos[:codigo_miniserie])
    unless miniserie_obj
      miniserie_obj = Miniserie.new(
        datos[:codigo_miniserie],
        datos[:titulo],
        datos[:genero],
        datos[:anio]
      )
      @repositorio_miniseries.save(miniserie_obj)
    end
    miniserie_obj
  end
end
