require_relative './constantes'
require_relative './detalle_contenido_data'
require_relative './errores'

class Catalogo
  attr_reader :repositorio_peliculas, :repositorio_miniseries,
              :repositorio_capitulos, :repositorio_series

  def initialize(repositorio_peliculas, repositorio_capitulos, repositorio_miniseries,
                 repositorio_series)
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_miniseries = repositorio_miniseries
    @repositorio_capitulos = repositorio_capitulos
    @repositorio_series = repositorio_series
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
    agregar_capitulos(lista_capitulos_miniseries, @repositorio_miniseries, Miniserie)
  end

  def agregar_capitulos_serie(lista_capitulos_series)
    agregar_capitulos(lista_capitulos_series, @repositorio_series, Serie)
  end

  def detalle_contenido(codigo)
    pelicula = @repositorio_peliculas.buscar_por_codigo(codigo)
    return DetalleContenidoData.new(titulo: pelicula.titulo, tipo: TIPO_PELICULA) if pelicula

    capitulo = @repositorio_capitulos.buscar_por_codigo(codigo)
    return nil if capitulo.nil?

    detalle_de_miniserie(codigo, capitulo) || detalle_de_serie(codigo, capitulo)
  end

  def todos_los_contenidos
    @repositorio_peliculas.all + @repositorio_miniseries.all + @repositorio_series.all
  end

  def obtener_novedades
    todos_los_contenidos.sort_by(&:created_on).reverse.first(5)
  end

  def reset
    [@repositorio_peliculas, @repositorio_capitulos,
     @repositorio_miniseries, @repositorio_series].each(&:delete_all)
  end

  private

  def agregar_capitulos(lista, repositorio, clase)
    cargadas = []
    lista.each do |capitulo_datos|
      capitulo_obj = procesar_capitulo(capitulo_datos, repositorio, clase)
      cargadas << capitulo_obj.codigo if capitulo_obj
    rescue DatoInvalidoError
      next
    end
    cargadas
  end

  def detalle_de_miniserie(codigo, capitulo)
    miniserie = @repositorio_miniseries.all.find { |m| m.capitulos[codigo.to_s] }
    return nil if miniserie.nil?

    DetalleContenidoData.new(titulo: miniserie.titulo, tipo: TIPO_MINISERIE,
                             capitulo: capitulo.numero)
  end

  def detalle_de_serie(codigo, capitulo)
    @repositorio_series.all.each do |serie|
      serie.temporadas.each_value do |temporada|
        next unless temporada.capitulos[codigo.to_s]

        return DetalleContenidoData.new(titulo: serie.titulo, tipo: TIPO_SERIE,
                                        capitulo: capitulo.numero,
                                        temporada: temporada.numero)
      end
    end
    nil
  end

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
    if contenido_obj
      raise DatoInvalidoError unless contenido_obj.titulo_coincide?(datos[:titulo])

      return contenido_obj
    end

    contenido_obj = clase.new(codigo, datos[:titulo], datos[:genero], datos[:anio])
    repositorio.save(contenido_obj)
    contenido_obj
  end
end
