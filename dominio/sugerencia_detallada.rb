require_relative './errores'

class SugerenciaDetallada
  attr_reader :contenido, :detalles

  def initialize(contenido, detalles)
    raise DatoInvalidoError, 'El contenido no puede ser nulo' if contenido.nil?

    @contenido = contenido
    @detalles = detalles
  end

  def codigo
    @contenido.codigo
  end

  def titulo
    @contenido.titulo
  end

  def genero
    @contenido.genero
  end

  def anio
    @contenido.anio
  end

  def tipo
    @contenido.tipo
  end

  def director
    @detalles&.director
  end

  def actores
    @detalles&.actores
  end

  def sinopsis
    @detalles&.sinopsis
  end
end
