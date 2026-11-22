class Contenidos
  include Enumerable
  NOVEDADES_CANTIDAD = 5

  def initialize
    @contenidos = []
    @indice = 0
  end

  def each(&block)
    @contenidos.each(&block)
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

  def mas_recientes
    recientes = @contenidos
                .each_with_index
                .sort_by { |contenido, i| [contenido.fecha_hora_actualizacion, -i] }
                .last(NOVEDADES_CANTIDAD)
                .reverse
                .map(&:first)
    construir(recientes)
  end

  def de_tipo(clase)
    filtrar { |contenido| contenido.is_a?(clase) }
  end

  private

  def construir(contenidos)
    contenidos.each_with_object(Contenidos.new) { |c, nuevos| nuevos.agregar(c) }
  end

  def filtrar(&condicion)
    construir(@contenidos.select(&condicion))
  end
end
