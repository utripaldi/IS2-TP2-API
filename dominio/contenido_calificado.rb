class ContenidoCalificado
  attr_reader :contenido, :likes, :dislikes

  def initialize(contenido, likes: 0, dislikes: 0)
    @contenido = contenido
    @likes = likes
    @dislikes = dislikes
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
end
