class SugerenciasLikes
  def initialize(catalogo, repositorio_visualizaciones, repositorio_calificaciones)
    @catalogo = catalogo
    @repositorio_visualizaciones = repositorio_visualizaciones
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

  def contenidos_elegibles(usuario)
    codigos_vistos = obtener_codigos_vistos(usuario)
    @catalogo.todos_los_contenidos.reject do |contenido|
      contenido.totalmente_visualizada_por?(codigos_vistos)
    end
  end

  def obtener_codigos_vistos(usuario)
    @repositorio_visualizaciones.buscar_por_usuario(usuario).map do |v|
      v.contenido.codigo
    end
  end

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
