class MapeadorSugerenciaLikes
  def self.to_json(sugerencia)
    {
      codigo: sugerencia.codigo,
      titulo: sugerencia.titulo,
      likes: sugerencia.likes
    }
  end
end
