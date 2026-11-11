class Sistema
  def initialize(repositorio_usuarios, repositorio_peliculas,
                 repositorio_miniseries, repositorio_capitulos, repositorio_series)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_miniseries = repositorio_miniseries
    @repositorio_capitulos = repositorio_capitulos
    @repositorio_series = repositorio_series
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
      capitulo_obj = procesar_capitulo(capitulo_datos, @repositorio_miniseries, Miniserie)
      cargadas << capitulo_obj.codigo if capitulo_obj
    rescue DatoInvalidoError
      next
    end
    cargadas
  end

  def registrar_capitulos_serie(lista_capitulos_series)
    cargadas = []
    lista_capitulos_series.each do |capitulo_datos|
      capitulo_obj = procesar_capitulo(capitulo_datos, @repositorio_series, Serie)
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

  def procesar_capitulo(datos, repositorio, clase)
    codigo_cap = datos[:codigo_capitulo]

    return nil if @repositorio_capitulos.buscar_por_codigo(codigo_cap)

    contenido_obj = contenido_por_codigo(datos, repositorio, clase)
    capitulo_obj = Capitulo.new(codigo_cap, datos[:numero])

    agregar_capitulo(contenido_obj, capitulo_obj, datos[:temporada])
    repositorio.save(contenido_obj)

    capitulo_obj
  end

  def agregar_capitulo(contenido_obj, capitulo_obj, temporada)
    if temporada
      contenido_obj.agregar_capitulo(capitulo_obj, temporada)
    else
      contenido_obj.agregar_capitulo(capitulo_obj)
    end
  end

  def contenido_por_codigo(datos, repositorio, clase)
    codigo = datos[:codigo_miniserie] || datos[:codigo_serie]
    contenido_obj = repositorio.buscar_por_codigo(codigo)
    unless contenido_obj
      contenido_obj = clase.new(
        codigo,
        datos[:titulo],
        datos[:genero],
        datos[:anio]
      )
      repositorio.save(contenido_obj)
    end
    contenido_obj
  end
end
