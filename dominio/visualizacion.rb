require_relative './errores'

class Visualizacion
  attr_reader :usuario, :contenido, :updated_on, :created_on
  attr_accessor :id

  def initialize(usuario, contenido, id = nil)
    @usuario = usuario
    @contenido = contenido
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

  def validar_parametros
    validar_usuario(@usuario)
    validar_contenido(@contenido)
  end
end
