require_relative './errores'
require_relative './contenido'

class Pelicula < Contenido
  def initialize(codigo, titulo, genero, anio, datos_persistencia = {})
    super(codigo, titulo, genero, anio, datos_persistencia[:id])
    @created_on = datos_persistencia[:created_on]
  end

  def usuario_dio_like?(calificaciones_usuario)
    calificacion = calificaciones_usuario.find do |c|
      c.visualizacion.contenido.codigo == codigo
    end
    return false if calificacion.nil?

    calificacion.like?
  end

  def tipo
    :pelicula
  end

  def totalmente_visualizada_por?(codigos_vistos)
    codigos_vistos.include?(codigo)
  end
end
