require_relative './abstract_repository'
require_relative './repositorio_visualizaciones'
require_relative '../dominio/calificacion'

class RepositorioCalificaciones < AbstractRepository
  self.table_name = :calificaciones
  self.model_class = 'Calificacion'

  def buscar_por_visualizacion(visualizacion)
    calificacion = dataset.first(visualizacion_id: visualizacion.id)
    calificacion.nil? ? nil : load_object(calificacion)
  end

  protected

  def load_object(a_hash)
    visualizacion = RepositorioVisualizaciones.new.find(a_hash[:visualizacion_id])
    Calificacion.new(visualizacion, a_hash[:puntaje], a_hash[:id])
  end

  def changeset(calificacion)
    {
      visualizacion_id: calificacion.visualizacion.id,
      puntaje: calificacion.puntaje
    }
  end
end
