require_relative './calificacion'
require_relative './errores'
require_relative './metrica_contenido'
require_relative './metricas_contenidos'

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

  def consultar_likes(usuario, contenidos)
    calificaciones = calificaciones_de_usuario(usuario)
    contenidos.select { |contenido| contenido.usuario_dio_like?(calificaciones) }
  end

  def metricas_por_contenidos(contenidos)
    agrupadas = calificaciones_por_usuario
    contenidos.each_with_object(MetricasContenidos.new) do |contenido, metricas|
      metricas.agregar(
        MetricaContenido.new(
          contenido.codigo,
          likes: calcular_likes(contenido, agrupadas),
          dislikes: calcular_dislikes(contenido, agrupadas)
        )
      )
    end
  end

  def reset
    @visualizaciones.delete_all
    @calificaciones.delete_all
  end

  private

  def calificaciones_de_usuario(usuario)
    @calificaciones.all.select { |calificacion| calificacion.de_usuario?(usuario) }
  end

  def calificaciones_por_usuario
    @calificaciones.all.group_by { |calificacion| calificacion.visualizacion.usuario.email }
  end

  def calcular_likes(contenido, agrupadas)
    agrupadas.values.count { |calificaciones| contenido.usuario_dio_like?(calificaciones) }
  end

  def calcular_dislikes(contenido, agrupadas)
    agrupadas.values.count { |calificaciones| contenido.usuario_dio_dislike?(calificaciones) }
  end
end
