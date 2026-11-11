require_relative './errores'

class Catalogo
  def initialize(repositorio_peliculas, repositorio_capitulos, repositorio_miniseries,
                 repositorio_series)
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_miniseries = repositorio_miniseries
    @repositorio_capitulos = repositorio_capitulos
    @repositorio_series = repositorio_series
  end

  def buscar_por_codigo(codigo)
    @repositorio_peliculas.buscar_por_codigo(codigo) ||
      @repositorio_capitulos.buscar_por_codigo(codigo)
  end

  def titulo_para(contenido)
    return contenido.titulo if contenido.respond_to?(:titulo)

    miniserie = @repositorio_miniseries.all.find do |item|
      item.capitulos.key?(contenido.codigo)
    end
    miniserie&.titulo
  end

  def agregar_peliculas(lista_peliculas)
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

  def agregar_capitulos_miniserie(lista_capitulos_miniseries)
    cargadas = []
    lista_capitulos_miniseries.each do |capitulo_datos|
      capitulo_obj = procesar_capitulo(capitulo_datos, @repositorio_miniseries, Miniserie)
      cargadas << capitulo_obj.codigo if capitulo_obj
    rescue DatoInvalidoError
      next
    end
    cargadas
  end

  def agregar_capitulos_serie(lista_capitulos_series)
    cargadas = []
    lista_capitulos_series.each do |capitulo_datos|
      capitulo_obj = procesar_capitulo(capitulo_datos, @repositorio_series, Serie)
      cargadas << capitulo_obj.codigo if capitulo_obj
    rescue DatoInvalidoError
      next
    end
    cargadas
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
