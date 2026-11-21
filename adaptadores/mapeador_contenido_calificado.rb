class MapeadorContenidoCalificado
  def self.to_json(contenido)
    {
      codigo: contenido.codigo,
      titulo: contenido.titulo,
      genero: contenido.genero,
      anio: contenido.anio,
      likes: contenido.likes,
      dislikes: contenido.dislikes
    }
  end
end
