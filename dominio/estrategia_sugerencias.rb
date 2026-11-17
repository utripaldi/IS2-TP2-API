class EstrategiaSugerencias
  def initialize(catalogo, repositorio_visualizaciones)
    @catalogo = catalogo
    @repositorio_visualizaciones = repositorio_visualizaciones
  end

  def sugerir(_usuario, _limite = nil)
    raise NotImplementedError, 'Subclase debe implementar #sugerir'
  end

  protected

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
end
