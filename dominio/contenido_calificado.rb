class ContenidoCalificado
  attr_reader :codigo, :titulo, :genero, :anio, :metrica

  def initialize(codigo:, titulo:, genero:, anio:, metrica:)
    @codigo = codigo
    @titulo = titulo
    @genero = genero
    @anio = anio
    @metrica = metrica
  end

  def likes
    @metrica.likes
  end

  def dislikes
    @metrica.dislikes
  end
end
