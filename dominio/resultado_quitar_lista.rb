class ResultadoQuitarLista
  attr_reader :contenido, :cantidad

  def initialize(contenido, cantidad)
    @contenido = contenido
    @cantidad = cantidad
  end
end
