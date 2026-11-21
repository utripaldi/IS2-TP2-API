require_relative './pelicula'
require_relative './serie'
require_relative './miniserie'
require_relative './contenido_calificado'
require_relative './contenidos_calificados'
require_relative './metrica_contenido'

class ReporteCalificaciones
  def initialize(catalogo, interacciones)
    @catalogo = catalogo
    @interacciones = interacciones
  end

  def peliculas
    contenidos_calificados(Pelicula)
  end

  def series
    contenidos_calificados(Serie)
  end

  def miniseries
    contenidos_calificados(Miniserie)
  end

  private

  def contenidos_calificados(clase)
    contenidos = @catalogo.contenidos
    metricas = @interacciones.metricas_por_contenidos(contenidos)
    seleccionados = contenidos.de_tipo(clase)
    calificados = ContenidosCalificados.new
    while seleccionados.hay_siguiente?
      calificados.agregar(calificado(seleccionados.siguiente, metricas))
    end

    calificados
  end

  def calificado(contenido, metricas)
    metrica = metricas[contenido.codigo] || MetricaContenido.new(likes: 0, dislikes: 0)
    ContenidoCalificado.new(
      codigo: contenido.codigo,
      titulo: contenido.titulo,
      genero: contenido.genero,
      anio: contenido.anio,
      metrica: metrica
    )
  end
end
