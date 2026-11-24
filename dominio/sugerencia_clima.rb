require_relative './errores'

class SugerenciaClima
  attr_reader :contenido, :clima

  def initialize(contenido, clima)
    raise DatoInvalidoError, 'El contenido no puede ser nulo' if contenido.nil?

    @contenido = contenido
    @clima = clima.to_sym
  end

  def codigo
    @contenido.codigo
  end

  def titulo
    @contenido.titulo
  end

  def tipo
    @contenido.tipo
  end
end
