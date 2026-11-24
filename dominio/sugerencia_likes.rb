require_relative './errores'

class SugerenciaLikes
  attr_reader :contenido, :likes

  def initialize(contenido, likes)
    raise DatoInvalidoError, 'El contenido no puede ser nulo' if contenido.nil?

    @contenido = contenido
    @likes = likes.to_i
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
