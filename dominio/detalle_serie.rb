require_relative './detalle_contenido'

class DetalleSerie < DetalleContenido
  attr_reader :capitulo, :temporada

  def initialize(titulo:, capitulo:, temporada:)
    super(titulo: titulo)
    @capitulo = capitulo
    @temporada = temporada
  end

  def descripcion
    "el capítulo #{capitulo} de la temporada #{temporada} de #{titulo}"
  end
end
