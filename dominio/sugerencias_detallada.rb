require_relative './estrategia_sugerencias'
require_relative './sugerencia_detallada'

class SugerenciasDetallada < EstrategiaSugerencias
  attr_accessor :proveedor_omdb

  def initialize(catalogo, repositorio_visualizaciones, proveedor_omdb)
    super(catalogo, repositorio_visualizaciones)
    @proveedor_omdb = proveedor_omdb
  end

  def sugerir(usuario, _limite = nil)
    candidatos = contenidos_elegibles(usuario)
    return [] if candidatos.empty?

    candidatos.shuffle.each do |candidato|
      detalles = @proveedor_omdb.obtener_detalles(candidato.titulo)
      next if detalles.nil?

      sugerencia = SugerenciaDetallada.new(candidato, detalles)
      return [sugerencia]
    end

    []
  end
end
