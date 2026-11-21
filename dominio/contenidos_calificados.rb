class ContenidosCalificados
  def initialize
    @contenidos = []
    @indice = 0
  end

  def agregar(contenido)
    @contenidos << contenido
    self
  end

  def siguiente
    return nil if @indice >= @contenidos.size

    contenido = @contenidos[@indice]
    @indice += 1
    contenido
  end

  def hay_siguiente?
    @indice < @contenidos.size
  end

  def vacio?
    @contenidos.empty?
  end
end
