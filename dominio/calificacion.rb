require_relative './errores'

class Calificacion
  PUNTAJE_MINIMO = 1
  PUNTAJE_MAXIMO = 5

  attr_reader :visualizacion, :puntaje, :updated_on, :created_on
  attr_accessor :id

  def initialize(visualizacion, puntaje, id = nil)
    @visualizacion = visualizacion
    @puntaje = puntaje.is_a?(String) ? Integer(puntaje, exception: false) : puntaje
    @id = id

    validar_parametros
  end

  def like?
    @puntaje >= 4
  end

  def dislike?
    @puntaje <= 2
  end

  private

  def validar_visualizacion(visualizacion)
    raise DatoInvalidoError if visualizacion.nil?
  end

  def validar_puntaje(puntaje)
    puntaje_valido = puntaje.is_a?(Integer) &&
                     puntaje.between?(PUNTAJE_MINIMO, PUNTAJE_MAXIMO)
    raise DatoInvalidoError unless puntaje_valido
  end

  def validar_parametros
    validar_visualizacion(@visualizacion)
    validar_puntaje(@puntaje)
  end
end
