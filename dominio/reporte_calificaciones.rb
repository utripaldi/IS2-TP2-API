require_relative './pelicula'
require_relative './serie'
require_relative './miniserie'

class ReporteCalificaciones
  def initialize(catalogo, interacciones)
    @catalogo = catalogo
    @interacciones = interacciones
  end

  def to_h
    contenidos = @catalogo.todos_los_contenidos
    metricas = @interacciones.metricas_por_contenidos(contenidos)

    {
      peliculas: enriquecer(contenidos.select { |c| c.is_a?(Pelicula) }, metricas),
      series: enriquecer(contenidos.select { |c| c.is_a?(Serie) }, metricas),
      miniseries: enriquecer(contenidos.select { |c| c.is_a?(Miniserie) }, metricas)
    }
  end

  private

  def enriquecer(contenidos, metricas)
    contenidos.map do |c|
      m = metricas[c.codigo] || { likes: 0, dislikes: 0 }
      {
        codigo: c.codigo,
        titulo: c.titulo,
        genero: c.genero,
        anio: c.anio,
        likes: m[:likes],
        dislikes: m[:dislikes]
      }
    end
  end
end
