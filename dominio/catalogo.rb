require_relative './errores'
require_relative './contenidos'
require_relative './capitulo_nuevo'
require_relative './pelicula'
require_relative './miniserie'
require_relative './serie'

class Catalogo
  attr_reader :repositorio_peliculas, :repositorio_miniseries,
              :repositorio_capitulos, :repositorio_series
  attr_accessor :proveedor_fecha

  def initialize(repositorio_peliculas, repositorio_capitulos, repositorio_miniseries,
                 repositorio_series, proveedor_fecha)
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_miniseries = repositorio_miniseries
    @repositorio_capitulos = repositorio_capitulos
    @repositorio_series = repositorio_series
    @proveedor_fecha = proveedor_fecha
  end

  def agregar_pelicula(pelicula)
    raise DatoInvalidoError, 'La película no es válida' unless pelicula.is_a?(Pelicula)

    pelicula.actualizar_fecha_hora(@proveedor_fecha.obtener_fecha_hora)
    return nil if @repositorio_peliculas.buscar_por_codigo(pelicula.codigo)

    @repositorio_peliculas.save(pelicula)
    pelicula.codigo
  end

  def agregar_capitulo_miniserie(capitulo)
    validar_capitulo(capitulo)
    return nil if @repositorio_capitulos.buscar_por_codigo(capitulo.capitulo.codigo)

    contenido = contenido_para(capitulo, @repositorio_miniseries, Miniserie)
    contenido.agregar_capitulo(capitulo.capitulo, @proveedor_fecha.obtener_fecha_hora)
    @repositorio_miniseries.save(contenido)
    capitulo.capitulo.codigo
  end

  def agregar_capitulo_serie(capitulo)
    validar_capitulo(capitulo)
    return nil if @repositorio_capitulos.buscar_por_codigo(capitulo.capitulo.codigo)

    contenido = contenido_para(capitulo, @repositorio_series, Serie)
    contenido.agregar_capitulo(capitulo.capitulo, capitulo.temporada,
                               @proveedor_fecha.obtener_fecha_hora)
    @repositorio_series.save(contenido)
    capitulo.capitulo.codigo
  end

  def buscar_contenido(codigo)
    todos_los_contenidos.find { |c| c.contiene?(codigo) }
  end

  def buscar_por_titulo(titulo)
    return nil if titulo.nil? || titulo.to_s.strip.empty?

    todos_los_contenidos.find { |c| c.titulo.casecmp?(titulo.to_s.strip) }
  end

  def detalle_contenido(codigo)
    buscar_contenido(codigo)&.detalle(codigo)
  end

  def todos_los_contenidos
    @repositorio_peliculas.all + @repositorio_miniseries.all + @repositorio_series.all
  end

  def contenidos
    contenidos = Contenidos.new
    todos_los_contenidos.each { |contenido| contenidos.agregar(contenido) }
    contenidos
  end

  def obtener_novedades
    contenidos = Contenidos.new
    todos_los_contenidos.each { |contenido| contenidos.agregar(contenido) }
    contenidos.mas_recientes
  end

  def reset
    [@repositorio_peliculas, @repositorio_capitulos,
     @repositorio_miniseries, @repositorio_series].each(&:delete_all)
  end

  private

  def validar_capitulo(capitulo)
    raise DatoInvalidoError, 'El capítulo no es válido' unless capitulo.is_a?(CapituloNuevo)
  end

  def contenido_para(capitulo, repositorio, clase)
    existente = repositorio.buscar_por_codigo(capitulo.codigo_contenido)
    return validar_titulo(existente, capitulo) if existente

    contenido = clase.new(capitulo.codigo_contenido, capitulo.titulo,
                          capitulo.genero, capitulo.anio)
    repositorio.save(contenido)
    contenido
  end

  def validar_titulo(contenido, capitulo)
    raise DatoInvalidoError unless contenido.titulo_coincide?(capitulo.titulo)

    contenido
  end
end
