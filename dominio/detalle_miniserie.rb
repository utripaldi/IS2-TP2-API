require_relative './detalle_contenido'

class DetalleMiniserie < DetalleContenido
  attr_reader :capitulo

  def initialize(titulo:, capitulo:)
    super(titulo: titulo)
    @capitulo = capitulo
  end

  def descripcion
    "el capítulo #{capitulo} de #{titulo}"
  end
end
