class Novedades
  include Enumerable

  def initialize(contenidos = [])
    @contenidos = contenidos
  end

  def each(&block)
    @contenidos.each(&block)
  end
end
