require_relative './estrategia_sugerencias'

class SugerenciasLikes < EstrategiaSugerencias
  def initialize(catalogo, repositorio_visualizaciones, repositorio_calificaciones)
    super(catalogo, repositorio_visualizaciones)
    @repositorio_calificaciones = repositorio_calificaciones
  end

  def sugerir(usuario, limite = nil)
    calificaciones_agrupadas = agrupar_calificaciones_por_usuario
    candidatos = contenidos_elegibles(usuario)

    con_likes = candidatos.map do |contenido|
      { codigo: contenido.codigo, titulo: contenido.titulo,
        likes: calcular_likes_totales(contenido, calificaciones_agrupadas) }
    end

    ordenados = con_likes.select { |c| c[:likes].positive? }
                         .sort_by { |c| -c[:likes] }

    limite ? ordenados.first(limite) : ordenados
  end

  private

  def agrupar_calificaciones_por_usuario
    @repositorio_calificaciones.all.group_by do |c|
      c.visualizacion.usuario.email
    end
  end

  def calcular_likes_totales(contenido, calificaciones_agrupadas)
    calificaciones_agrupadas.values.count do |calificaciones_usr|
      contenido.usuario_dio_like?(calificaciones_usr)
    end
  end
end
