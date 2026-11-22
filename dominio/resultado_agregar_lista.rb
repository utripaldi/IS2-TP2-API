class ResultadoAgregarLista
  attr_reader :contenido, :cantidad

  def initialize(contenido, cantidad, agregado)
    @contenido = contenido
    @cantidad = cantidad
    @agregado = agregado
  end

  def agregado?
    @agregado
  end
end
