class MapeadorSugerenciaDetallada
  def self.to_json(sugerencia)
    {
      codigo: sugerencia.codigo,
      titulo: sugerencia.titulo,
      genero: sugerencia.genero,
      anio: sugerencia.anio,
      tipo: sugerencia.tipo.to_s,
      director: sugerencia.director,
      actores: sugerencia.actores,
      sinopsis: sugerencia.sinopsis
    }
  end
end
