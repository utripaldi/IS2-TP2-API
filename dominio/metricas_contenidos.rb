class MetricasContenidos
  def initialize
    @metricas_por_codigo = {}
  end

  def agregar(codigo, metrica)
    @metricas_por_codigo[codigo] = metrica
    self
  end

  def [](codigo)
    @metricas_por_codigo[codigo]
  end

  def para(codigo)
    self[codigo]
  end
end
