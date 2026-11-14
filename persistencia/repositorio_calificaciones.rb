require_relative './abstract_repository'
require_relative './repositorio_visualizaciones'
require_relative '../dominio/calificacion'

class RepositorioCalificaciones < AbstractRepository
  self.table_name = :calificaciones
  self.model_class = 'Calificacion'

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
