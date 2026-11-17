require_relative './estrategia_sugerencias'
require_relative './interacciones'

class SugerenciasLikes < EstrategiaSugerencias
  def initialize(catalogo, repositorio_visualizaciones, interacciones)
    super(catalogo, repositorio_visualizaciones)
    @interacciones = interacciones
  end

  def sugerir(usuario, limite = nil)
    candidatos = contenidos_elegibles(usuario)
    likes_map = @interacciones.likes_por_contenidos(candidatos)

    con_likes = candidatos.map do |contenido|
      { codigo: contenido.codigo, titulo: contenido.titulo,
        likes: likes_map[contenido.codigo] }
    end

    ordenados = con_likes.select { |c| c[:likes].positive? }
                         .sort_by { |c| -c[:likes] }

    limite ? ordenados.first(limite) : ordenados
  end
end
