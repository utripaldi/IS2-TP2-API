require_relative './calificacion'
require_relative './errores'

class Interacciones
  attr_reader :visualizaciones, :calificaciones

  def initialize(repositorio_visualizaciones, repositorio_calificaciones)
    @visualizaciones = repositorio_visualizaciones
    @calificaciones = repositorio_calificaciones
  end

  def registrar_calificacion(usuario, codigo_contenido, puntaje)
    visualizacion = @visualizaciones.buscar_visualizacion_usuario_codigo(usuario,
                                                                         codigo_contenido)
    raise VisualizacionInexistenteError if visualizacion.nil?

    calificacion_existente = @calificaciones.buscar_por_visualizacion(visualizacion)
    raise CalificacionExistenteError if calificacion_existente

    calificacion = Calificacion.new(visualizacion, puntaje)
    @calificaciones.save(calificacion)
    calificacion
  end

  def reset
    @calificaciones.delete_all
    @visualizaciones.delete_all
  end
end
