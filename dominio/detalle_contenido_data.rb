class DetalleContenidoData
  attr_reader :titulo, :tipo, :capitulo, :temporada

  def initialize(titulo:, tipo:, capitulo: nil, temporada: nil)
    @titulo = titulo
    @tipo = tipo
    @capitulo = capitulo
    @temporada = temporada
  end
end
