class DetalleContenido
  attr_reader :titulo

  def initialize(titulo:)
    @titulo = titulo
  end

  def descripcion
    raise NotImplementedError, "#{self.class} debe implementar #descripcion"
  end

  def to_h
    { descripcion: descripcion }
  end
end
