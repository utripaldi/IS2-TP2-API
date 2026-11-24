class MapeadorSugerenciaClima
  def self.to_json(sugerencia)
    {
      codigo: sugerencia.codigo,
      titulo: sugerencia.titulo,
      tipo: sugerencia.tipo,
      clima: sugerencia.clima
    }
  end
end
