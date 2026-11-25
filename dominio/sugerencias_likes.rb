require_relative './estrategia_sugerencias'
require_relative './interacciones'
require_relative './sugerencia_likes'

class SugerenciasLikes < EstrategiaSugerencias
  def initialize(catalogo, repositorio_visualizaciones, interacciones)
    super(catalogo, repositorio_visualizaciones)
    @interacciones = interacciones
  end

  def sugerir(usuario, limite = nil)
    candidatos = contenidos_elegibles(usuario)
    metricas = @interacciones.metricas_por_contenidos(candidatos)

    con_likes = candidatos.map do |contenido|
      SugerenciaLikes.new(contenido, metricas.para(contenido.codigo).likes)
    end

    ordenados = con_likes.select { |sug| sug.likes.positive? }
                         .sort_by { |sug| -sug.likes }

    limite ? ordenados.first(limite) : ordenados
  end
end
