require_relative './metrica_contenido'

class MetricasContenidos
  include Enumerable

  def initialize(metricas = [])
    @metricas = metricas
    @por_codigo = metricas.each_with_object({}) do |metrica, indice|
      indice[metrica.codigo] = metrica if metrica.codigo
    end
  end

  def agregar(codigo_o_metrica, metrica = nil)
    codigo, metrica = normalizar(codigo_o_metrica, metrica)
    @metricas << metrica
    @por_codigo[codigo] = metrica
    self
  end

  def [](codigo)
    @por_codigo[codigo]
  end

  def para(codigo)
    @por_codigo.fetch(codigo) { MetricaContenido.new(codigo) }
  end

  def each(&block)
    @metricas.each(&block)
  end

  def empty?
    @metricas.empty?
  end

  def size
    @metricas.size
  end

  private

  def normalizar(codigo_o_metrica, metrica)
    if metrica
      metrica.codigo = codigo_o_metrica
      [codigo_o_metrica, metrica]
    else
      [codigo_o_metrica.codigo, codigo_o_metrica]
    end
  end
end
