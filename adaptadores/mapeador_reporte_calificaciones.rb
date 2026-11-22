require_relative './mapeador_contenido_calificado'

class MapeadorReporteCalificaciones
  def self.to_json(reporte)
    {
      peliculas: reporte.peliculas.map { |c| MapeadorContenidoCalificado.to_json(c) },
      series: reporte.series.map { |c| MapeadorContenidoCalificado.to_json(c) },
      miniseries: reporte.miniseries.map { |c| MapeadorContenidoCalificado.to_json(c) }
    }
  end
end
