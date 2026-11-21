require_relative './calificacion'
require_relative './errores'
require_relative './metricas_contenidos'
require_relative './metrica_contenido'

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

  def likes_por_contenidos(contenidos)
    agrupadas = calificaciones_por_usuario
    contenidos.each_with_object({}) do |contenido, hash|
      hash[contenido.codigo] = calcular_likes(contenido, agrupadas)
    end
  end

  def metricas_por_contenidos(contenidos)
    agrupadas = calificaciones_por_usuario
    metricas = MetricasContenidos.new
    while contenidos.hay_siguiente?
      contenido = contenidos.siguiente
      metricas.agregar(
        contenido.codigo,
        MetricaContenido.new(
          likes: calcular_likes(contenido, agrupadas),
          dislikes: calcular_dislikes(contenido, agrupadas)
        )
      )
    end
    metricas
  end

  def reset
    @calificaciones.delete_all
    @visualizaciones.delete_all
  end

  private

  def calificaciones_por_usuario
    @calificaciones.all.group_by do |c|
      c.visualizacion.usuario.email
    end
  end

  def calcular_likes(contenido, calificaciones_agrupadas)
    calificaciones_agrupadas.values.count do |califs_usr|
      contenido.usuario_dio_like?(califs_usr)
    end
  end

  def calcular_dislikes(contenido, calificaciones_agrupadas)
    calificaciones_agrupadas.values.count do |califs_usr|
      contenido.usuario_dio_dislike?(califs_usr)
    end
  end
end
