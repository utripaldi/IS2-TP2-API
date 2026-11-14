require_relative './errores'

class Calificacion
  PUNTAJE_MINIMO = 1
  PUNTAJE_MAXIMO = 5

  attr_reader :usuario, :contenido, :puntaje, :updated_on, :created_on
  attr_accessor :id

  def initialize(usuario, contenido, puntaje, id = nil)
    @usuario = usuario
    @contenido = contenido
    @puntaje = puntaje.is_a?(String) ? Integer(puntaje, exception: false) : puntaje
    @id = id

    validar_parametros
  end

  private

  def validar_usuario(usuario)
    raise DatoInvalidoError if usuario.nil?
  end

  def validar_contenido(contenido)
    raise DatoInvalidoError if contenido.nil?
  end

  def validar_puntaje(puntaje)
    puntaje_valido = puntaje.is_a?(Integer) &&
                     puntaje.between?(PUNTAJE_MINIMO, PUNTAJE_MAXIMO)
    raise DatoInvalidoError unless puntaje_valido
  end

  def validar_parametros
    validar_usuario(@usuario)
    validar_contenido(@contenido)
    validar_puntaje(@puntaje)
  end
end
