require_relative './pelicula'
require_relative './serie'
require_relative './miniserie'
require_relative './contenido_calificado'

class ReporteCalificaciones
  attr_reader :peliculas, :series, :miniseries

  def initialize(catalogo, interacciones)
    @catalogo = catalogo
    @interacciones = interacciones
    construir_reporte
  end

  private

  def construir_reporte
    contenidos = @catalogo.todos_los_contenidos
    metricas = @interacciones.metricas_por_contenidos(contenidos)

    @peliculas = armar_grupo(contenidos.select { |c| c.is_a?(Pelicula) }, metricas)
    @series = armar_grupo(contenidos.select { |c| c.is_a?(Serie) }, metricas)
    @miniseries = armar_grupo(contenidos.select { |c| c.is_a?(Miniserie) }, metricas)
  end

  def armar_grupo(contenidos, metricas)
    contenidos.map do |c|
      metrica = metricas.para(c.codigo)
      ContenidoCalificado.new(
        c,
        likes: metrica.likes,
        dislikes: metrica.dislikes
      )
    end
  end
end
